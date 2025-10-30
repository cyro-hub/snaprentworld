"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
var __awaiter = (this && this.__awaiter) || function (thisArg, _arguments, P, generator) {
    function adopt(value) { return value instanceof P ? value : new P(function (resolve) { resolve(value); }); }
    return new (P || (P = Promise))(function (resolve, reject) {
        function fulfilled(value) { try { step(generator.next(value)); } catch (e) { reject(e); } }
        function rejected(value) { try { step(generator["throw"](value)); } catch (e) { reject(e); } }
        function step(result) { result.done ? resolve(result.value) : adopt(result.value).then(fulfilled, rejected); }
        step((generator = generator.apply(thisArg, _arguments || [])).next());
    });
};
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const passport_1 = __importDefault(require("passport"));
const tsyringe_1 = require("tsyringe");
const user_1 = require("../models/user");
const jsonwebservices_1 = __importDefault(require("../services/jsonwebservices"));
require("../config/passport");
const responseManager_1 = __importDefault(require("../managers/responseManager"));
const uuid_1 = require("uuid");
const googleVerifier_1 = require("../config/googleVerifier");
const tokenService_1 = require("../services/tokenService");
const transactionManager_1 = __importDefault(require("../managers/transactionManager"));
const errorManager_1 = __importDefault(require("../managers/errorManager"));
let AuthController = class AuthController {
    constructor(asyncHandler, jwt, transactionManager, tokenService, responseManager) {
        this.asyncHandler = asyncHandler;
        this.jwt = jwt;
        this.transactionManager = transactionManager;
        this.tokenService = tokenService;
        this.responseManager = responseManager;
        this.register = this.asyncHandler.handler((req, res) => __awaiter(this, void 0, void 0, function* () {
            return this.transactionManager.withTransaction(() => __awaiter(this, void 0, void 0, function* () {
                const session = this.transactionManager.session;
                const { email, password, fullName } = req.body;
                if (!email || !password) {
                    return this.responseManager
                        .error("Email and password are required")
                        .send(res, 400);
                }
                const existingUser = yield user_1.User.findOne({ email }).session(session);
                if (existingUser) {
                    return this.responseManager.error("User already exists").send(res, 409);
                }
                const [newUser] = yield user_1.User.create([
                    {
                        email,
                        password,
                        isVerified: true,
                        provider: "local",
                        fullName,
                    },
                ], { session });
                yield this.tokenService.addPurchase(newUser._id, (0, uuid_1.v4)(), 10, session == null ? undefined : session);
                const accessToken = this.jwt.generateAccessToken({
                    _id: newUser.id,
                    email: newUser.email,
                });
                const refreshToken = this.jwt.generateRefreshToken({ _id: newUser.id });
                return this.responseManager
                    .auth("User registered successfully", {
                    accessToken,
                    refreshToken,
                    tokenType: "Bearer",
                    expiresIn: this.jwt.accessTokenExpiry,
                }, {
                    _id: newUser._id,
                    email: newUser.email,
                    fullName: newUser.fullName,
                    image: newUser.image || "",
                    phone: newUser.phone || "",
                    provider: newUser.provider,
                })
                    .send(res, 201);
            }));
        }));
        this.login = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            passport_1.default.authenticate("local", { session: false }, (err, user, info) => __awaiter(this, void 0, void 0, function* () {
                try {
                    if (err)
                        return next(err);
                    if (!user) {
                        return this.responseManager
                            .error((info === null || info === void 0 ? void 0 : info.message) || "Unauthorized")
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
                    yield user.save();
                    return this.responseManager
                        .auth("Login successful", {
                        accessToken,
                        refreshToken,
                        tokenType: "Bearer",
                        expiresIn: this.jwt.accessTokenExpiry,
                    }, {
                        _id: user._id,
                        email: user.email,
                        fullName: user.fullName,
                        image: user.image || "",
                        phone: user.phone || "",
                        provider: user.provider,
                    })
                        .send(res, 200);
                }
                catch (error) {
                    return this.responseManager
                        .error("An error occurred during login")
                        .send(res, 500);
                }
            }))(req, res, next);
        }));
        this.loginWithGoogle = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            return this.transactionManager.withTransaction(() => __awaiter(this, void 0, void 0, function* () {
                const session = this.transactionManager.session;
                const { idToken } = req.body;
                if (!idToken) {
                    return this.responseManager
                        .error("Missing Google ID token")
                        .send(res, 400);
                }
                const payload = yield (0, googleVerifier_1.verifyGoogleToken)(idToken);
                if (!(payload === null || payload === void 0 ? void 0 : payload.email)) {
                    return this.responseManager
                        .error("Invalid Google token")
                        .send(res, 400);
                }
                let user = yield user_1.User.findOne({ email: payload.email }).session(session);
                if (!user) {
                    const [newUser] = yield user_1.User.create([
                        {
                            email: payload.email,
                            fullName: payload.name,
                            image: payload.picture,
                            googleId: payload.sub,
                            provider: "google",
                            password: "google",
                            isVerified: true,
                        },
                    ], { session });
                    user = newUser;
                    const xReferenceId = (0, uuid_1.v4)();
                    yield this.tokenService.addPurchase(user._id, xReferenceId, 10, session == null ? undefined : session);
                }
                const accessToken = this.jwt.generateAccessToken({
                    _id: user.id,
                    email: user.email,
                });
                const refreshToken = this.jwt.generateRefreshToken({ _id: user.id });
                user.refreshToken = refreshToken;
                yield user.save({ session });
                return this.responseManager
                    .auth("Login successful", {
                    accessToken,
                    refreshToken,
                    tokenType: "Bearer",
                    expiresIn: this.jwt.accessTokenExpiry,
                }, {
                    _id: user._id,
                    email: user.email,
                    fullName: user.fullName,
                    image: user.image || "",
                    phone: user.phone || "",
                    provider: user.provider,
                })
                    .send(res, 200);
            }));
        }));
        this.changePassword = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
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
            const user = yield user_1.User.findById(userId);
            if (!user)
                return this.responseManager.error("User not found").send(res, 404);
            const isMatch = yield user.comparePassword(currentPassword);
            if (!isMatch) {
                return this.responseManager
                    .error("Current password is incorrect")
                    .send(res, 400);
            }
            user.password = newPassword;
            yield user.save();
            return this.responseManager
                .success("Password changed successfully")
                .send(res, 200);
        }));
        this.authenticate = this.asyncHandler.handler((req, res, next) => {
            const authHeader = req.headers.authorization;
            const token = authHeader === null || authHeader === void 0 ? void 0 : authHeader.split(" ")[1];
            if (!token) {
                return this.responseManager.error("Unauthorised!").send(res, 401);
            }
            const result = this.jwt.verifyAccessToken(token);
            if (!result.valid) {
                return this.responseManager
                    .error(result.expired
                    ? "Please signin or create an account"
                    : "You don't have access to this feature")
                    .send(res, 401);
            }
            req.user = result.payload;
            next();
        });
        this.refreshToken = this.asyncHandler.handler((req, res) => __awaiter(this, void 0, void 0, function* () {
            const { refreshToken } = req.body;
            if (!refreshToken) {
                return this.responseManager
                    .error("Refresh token required")
                    .send(res, 401);
            }
            const result = this.jwt.verifyRefreshToken(refreshToken);
            if (!result.valid || !result.payload) {
                return this.responseManager
                    .error(result.expired ? "Refresh token expired" : "Invalid refresh token")
                    .send(res, 403);
            }
            const user = yield user_1.User.findById(result.payload._id);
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
        }));
        this.getUserId = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            const authHeader = req.headers.authorization;
            const token = authHeader === null || authHeader === void 0 ? void 0 : authHeader.split(" ")[1];
            if (!token)
                return next();
            const result = this.jwt.verifyAccessToken(token);
            if (result.valid) {
                req.user = result.payload;
            }
            next();
        }));
        this.verifyToken = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            return res.status(200).json({ status: "ok", message: "Token is valid" });
        }));
    }
};
AuthController = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [errorManager_1.default,
        jsonwebservices_1.default,
        transactionManager_1.default,
        tokenService_1.TokenServices,
        responseManager_1.default])
], AuthController);
exports.default = AuthController;
