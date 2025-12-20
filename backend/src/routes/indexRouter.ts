import { injectable } from "tsyringe";
import { Router } from "express";
import PropertyRouter from "./propertyRouter";
import AuthRouter from "./authRouter";
import RateLimiterService from "../managers/rateLimitingManager";
import UserRouter from "./userRouter";
import AuthController from "../controllers/authController";
import ReelsRouter from "./propertyReelsRouter";
import TokenRouter from "./tokenRouter";
import PropertyTypeRouter from "./propertyTypeRouter";
import LocationRouter from "./locationRouter";
import PropertyDraftRouter from "./propertyDraftRouter";

@injectable()
export default class AppRouter {
  public appRouter: Router;

  constructor(
    private propertyRouter: PropertyRouter,
    private propertyDraftRouter: PropertyDraftRouter,
    private reelsRouter: ReelsRouter,
    private authRouter: AuthRouter,
    private tokenRouter: TokenRouter,
    private rateLimiter: RateLimiterService,
    private userRouter: UserRouter,
    private propertyTypeRouter: PropertyTypeRouter,
    private authController: AuthController,
    private locationRouter: LocationRouter
  ) {
    this.appRouter = Router();
    this.initializeRoutes();
  }

  private initializeRoutes() {
    this.appRouter.use(
      "/properties",
      this.rateLimiter.searchLimiter,
      this.propertyRouter.propertyRouter
    );

    this.appRouter.use(
      "/properties/drafts",
      this.rateLimiter.searchLimiter,
      this.propertyDraftRouter.propertyDraftRouter
    );

    this.appRouter.use(
      "/reels",
      this.rateLimiter.searchLimiter,
      this.reelsRouter.reelsRouter
    );

    this.appRouter.use(
      "/property-types",
      this.rateLimiter.searchLimiter,
      this.propertyTypeRouter.router
    );

    this.appRouter.use(
      "/auth",
      this.rateLimiter.loginLimiter,
      this.authRouter.authRouter
    );

    this.appRouter.use(
      "/users",
      this.rateLimiter.loginLimiter,
      this.authController.authenticate,
      this.userRouter.userRouter
    );

    this.appRouter.use(
      "/token",
      this.rateLimiter.loginLimiter,
      this.tokenRouter.tokenRouter
    );

    this.appRouter.use(
      "/locations",
      this.rateLimiter.searchLimiter,
      this.locationRouter.locationRouter
    );
  }
}
