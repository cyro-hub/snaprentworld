import { Router } from "express";
import { injectable } from "tsyringe";
import AuthController from "../controllers/authController";
import RateLimiterService from "../managers/rateLimitingManager";
import ReelsController from "../controllers/reelsController";

@injectable()
export default class ReelsRouter {
  public reelsRouter: Router;
  constructor(
    private reelsController: ReelsController,
    private authController: AuthController,
    private rateLimiter: RateLimiterService
  ) {
    this.reelsRouter = Router();
    this.initRoutes();
  }

  private initRoutes(): void {
    this.reelsRouter
      .route("/comments/:_commentId/reactions")
      .post(
        this.rateLimiter.loginLimiter,
        this.authController.authenticate,
        this.reelsController.addCommentReaction
      );

    this.reelsRouter
      .route("/properties/:_propertyId/reactions")
      .post(
        this.rateLimiter.loginLimiter,
        this.authController.authenticate,
        this.reelsController.addReactionToProperty
      );

    this.reelsRouter
      .route("/:_id/comments")
      .post(
        this.rateLimiter.loginLimiter,
        this.authController.authenticate,
        this.reelsController.addComment
      );

    this.reelsRouter
      .route("/:_id/comments")
      .get(
        this.rateLimiter.searchLimiter,
        this.authController.getUserId,
        this.reelsController.getComments
      );

    this.reelsRouter
      .route("/search")
      .get(
        this.rateLimiter.searchLimiter,
        this.authController.getUserId,
        this.reelsController.getReels
      );
  }
}
