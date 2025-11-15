import passport from "passport";
import { injectable } from "tsyringe";
import { Request, Response, NextFunction } from "express";
import { User } from "../models/user";
import Jwt from "../services/jsonwebservices";
import "../config/passport";
import ResponseManager from "../managers/responseManager";
import { v4 as uuidv4 } from "uuid";
import { verifyGoogleToken } from "../config/googleVerifier";
import { TokenServices } from "../services/tokenService";
import TransactionManager from "../managers/transactionManager";
import ErrorManager from "../managers/errorManager";

@injectable()
export default class AuthController {
  constructor(
    private readonly asyncHandler: ErrorManager,
    private jwt: Jwt,
    protected transactionManager: TransactionManager,

    private tokenService: TokenServices,
    private responseManager: ResponseManager
  ) {}

  register = this.asyncHandler.handler(async (req: Request, res: Response) => {
    return this.transactionManager.withTransaction(async () => {
      const session = this.transactionManager.session;
      const { email, password, fullName } = req.body;

      if (!email || !password) {
        return this.responseManager
          .error("Email and password are required")
          .send(res, 400);
      }

      const existingUser = await User.findOne({ email }).session(session);
      if (existingUser) {
        return this.responseManager.error("User already exists").send(res, 409);
      }

      const [newUser] = await User.create(
        [
          {
            email,
            password,
            isVerified: true,
            provider: "local",
            fullName,
          },
        ],
        { session }
      );

      await this.tokenService.addPurchase(
        newUser._id,
        uuidv4(),
        10,
        session == null ? undefined : session
      );

      const accessToken = this.jwt.generateAccessToken({
        _id: newUser.id,
        email: newUser.email,
      });

      const refreshToken = this.jwt.generateRefreshToken({ _id: newUser.id });

      return this.responseManager
        .auth(
          "User registered successfully",
          {
            accessToken,
            refreshToken,
            tokenType: "Bearer",
            expiresIn: this.jwt.accessTokenExpiry,
          },
          {
            _id: newUser._id,
            email: newUser.email,
            fullName: newUser.fullName,
            image: newUser.image || "",
            phone: newUser.phone || "",
            provider: newUser.provider,
          }
        )
        .send(res, 201);
    });
  });

  login = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      passport.authenticate(
        "local",
        { session: false },
        async (err: any, user: any, info: any) => {
          try {
            if (err) return next(err);

            if (!user) {
              return this.responseManager
                .error(info?.message || "Unauthorized")
                .send(res, 401);
            }

            const accessToken = this.jwt.generateAccessToken({
              _id: user.id,
              email: user.email,
            });

            const refreshToken = this.jwt.generateRefreshToken({
              _id: user.id,
            });

            user.refreshToken = refreshToken;
            await user.save();

            return this.responseManager
              .auth(
                "Login successful",
                {
                  accessToken,
                  refreshToken,
                  tokenType: "Bearer",
                  expiresIn: this.jwt.accessTokenExpiry,
                },
                {
                  _id: user._id,
                  email: user.email,
                  fullName: user.fullName,
                  image: user.image || "",
                  phone: user.phone || "",
                  provider: user.provider,
                }
              )
              .send(res, 200);
          } catch (error) {
            return this.responseManager
              .error("An error occurred during login")
              .send(res, 500);
          }
        }
      )(req, res, next);
    }
  );

  loginWithGoogle = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      return this.transactionManager.withTransaction(async () => {
        const session = this.transactionManager.session;
        const { idToken } = req.body;

        if (!idToken) {
          return this.responseManager
            .error("Missing Google ID token")
            .send(res, 400);
        }

        const payload = await verifyGoogleToken(idToken);

        if (!payload?.email) {
          return this.responseManager
            .error("Invalid Google token")
            .send(res, 400);
        }

        let user = await User.findOne({ email: payload.email }).session(
          session
        );

        if (!user) {
          const [newUser] = await User.create(
            [
              {
                email: payload.email,
                fullName: payload.name,
                image: payload.picture,
                googleId: payload.sub,
                provider: "google",
                password: "google",
                isVerified: true,
              },
            ],
            { session }
          );

          user = newUser;

          const xReferenceId = uuidv4();

          await this.tokenService.addPurchase(
            user._id,
            xReferenceId,
            10,
            session == null ? undefined : session
          );
        }

        const accessToken = this.jwt.generateAccessToken({
          _id: user.id,
          email: user.email,
        });

        const refreshToken = this.jwt.generateRefreshToken({ _id: user.id });

        user.refreshToken = refreshToken;
        await user.save({ session });

        console.log({
          accessToken,
          refreshToken,
          tokenType: "Bearer",
          expiresIn: this.jwt.accessTokenExpiry,
        });

        return this.responseManager
          .auth(
            "Login successful",
            {
              accessToken,
              refreshToken,
              tokenType: "Bearer",
              expiresIn: this.jwt.accessTokenExpiry,
            },
            {
              _id: user._id,
              email: user.email,
              fullName: user.fullName,
              image: user.image || "",
              phone: user.phone || "",
              provider: user.provider,
            }
          )
          .send(res, 200);
      });
    }
  );

  changePassword = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const { currentPassword, newPassword } = req.body;

      if (currentPassword === newPassword) {
        return this.responseManager
          .error("Don't you dare with me again")
          .send(res, 400);
      }

      if (!currentPassword || !newPassword) {
        return this.responseManager
          .error("All fields are required")
          .send(res, 400);
      }

      const user = await User.findById(userId);
      if (!user)
        return this.responseManager.error("User not found").send(res, 404);

      const isMatch = await user.comparePassword(currentPassword);

      if (!isMatch) {
        return this.responseManager
          .error("Current password is incorrect")
          .send(res, 400);
      }

      user.password = newPassword;
      await user.save();

      return this.responseManager
        .success("Password changed successfully")
        .send(res, 200);
    }
  );

  authenticate = this.asyncHandler.handler(
    (req: Request, res: Response, next: NextFunction) => {
      const authHeader = req.headers.authorization;
      const token = authHeader?.split(" ")[1];

      if (!token) {
        return this.responseManager.error("Unauthorised!").send(res, 401);
      }

      const result = this.jwt.verifyAccessToken(token);

      if (!result.valid) {
        return this.responseManager
          .error(
            result.expired
              ? "Please signin or create an account"
              : "You don't have access to this feature"
          )
          .send(res, 401);
      }

      req.user = result.payload;

      next();
    }
  );

  refreshToken = this.asyncHandler.handler(
    async (req: Request, res: Response) => {
      const { refreshToken } = req.body;

      if (!refreshToken) {
        return this.responseManager
          .error("Refresh token required")
          .send(res, 401);
      }

      const result = this.jwt.verifyRefreshToken(refreshToken);

      if (!result.valid || !result.payload) {
        return this.responseManager
          .error(
            result.expired ? "Refresh token expired" : "Invalid refresh token"
          )
          .send(res, 403);
      }

      const user = await User.findById(result.payload._id);
      if (!user) {
        return this.responseManager.error("User not found").send(res, 404);
      }

      const newAccessToken = this.jwt.generateAccessToken({
        _id: user.id,
        email: user.email,
      });

      const newRefreshToken = this.jwt.generateRefreshToken({ _id: user.id });

      return this.responseManager
        .success("Token refreshed successfully", {
          tokens: {
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
            tokenType: "Bearer",
            expiresIn: "1m",
          },
          user: {
            _id: user._id,
            email: user.email,
            fullName: user.fullName,
            image: user.image || "",
            phone: user.phone || "",
          },
        })
        .send(res, 200);
    }
  );

  getUserId = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const authHeader = req.headers.authorization;
      const token = authHeader?.split(" ")[1];

      if (!token) return next();

      const result = this.jwt.verifyAccessToken(token);

      if (result.valid) {
        req.user = result.payload;
      }

      next();
    }
  );

  verifyToken = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      return res.status(200).json({ status: "ok", message: "Token is valid" });
    }
  );
}
