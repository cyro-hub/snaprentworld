import { Router } from "express";
import { injectable } from "tsyringe";
import AuthController from "../controllers/authController";
import RateLimiterService from "../managers/rateLimitingManager";
import PropertyDraftController from "../controllers/propertyDraftController";

@injectable()
export default class PropertyDraftRouter {
  public propertyDraftRouter: Router;
  constructor(
    private propertyDraftController: PropertyDraftController,
    private authController: AuthController,
    private rateLimiter: RateLimiterService
  ) {
    this.propertyDraftRouter = Router();
    this.initRoutes();
  }

  private initRoutes(): void {
    this.propertyDraftRouter
      .route("/")
      .get(
        this.rateLimiter.loginLimiter,
        this.authController.authenticate,
        this.propertyDraftController.getActiveDraft
      );

    this.propertyDraftRouter
      .route("/save")
      .post(
        this.rateLimiter.loginLimiter,
        this.authController.authenticate,
        this.propertyDraftController.saveDraft
      );
  }
}
