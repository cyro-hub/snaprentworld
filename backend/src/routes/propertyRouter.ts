import { Router } from "express";
import { injectable } from "tsyringe";
import PropertyController from "../controllers/propertyController";
import AuthController from "../controllers/authController";
import RateLimiterService from "../managers/rateLimitingManager";

@injectable()
export default class PropertyRouter {
  public propertyRouter: Router;
  constructor(
    private propertyController: PropertyController,
    private authController: AuthController,
    private rateLimiter: RateLimiterService
  ) {
    this.propertyRouter = Router();
    this.initRoutes();
  }

  private initRoutes(): void {
    this.propertyRouter
      .route("/")
      .post(
        this.rateLimiter.loginLimiter,
        // this.authController.authenticate,
        this.propertyController.createProperty
      );

    this.propertyRouter
      .route("/:_id")
      .put(
        this.rateLimiter.loginLimiter,
        this.authController.authenticate,
        this.propertyController.updateProperty
    );
    
    this.propertyRouter
      .route("/activate/:_id")
      .put(
        this.rateLimiter.loginLimiter,
        this.authController.authenticate,
        this.propertyController.updateProperty
      );

    this.propertyRouter
      .route("/")
      .get(this.authController.getUserId, this.propertyController.getProperty);

    this.propertyRouter
      .route("/owner")
      .get(
        this.authController.authenticate,
        this.propertyController.getOwnersProperties
      );

    this.propertyRouter
      .route("/nearby")
      .get(
        this.authController.getUserId,
        this.propertyController.getNearByProperties
      );

    this.propertyRouter
      .route("/search")
      .get(
        this.authController.getUserId,
        this.propertyController.searchPropertiesWithFilters
      );

    this.propertyRouter
      .route("/explore")
      .get(
        this.authController.getUserId,
        this.propertyController.searchPropertiesWithGeospatial
      );

    this.propertyRouter
      .route("/cities")
      .get(this.propertyController.getUniqueCities);

    this.propertyRouter
      .route("/favourite")
      .post(
        this.authController.getUserId,
        this.propertyController.getFavouriteProperties
      );

    this.propertyRouter
      .route("/property-files")
      .post(
        this.authController.authenticate,
        this.propertyController.uploadPropertyMedia
      );

    //reports on properties
    this.propertyRouter
      .route("/:_id/report")
      .post(this.propertyController.addPropertyReport);

    //ratings and reviews of properties
    this.propertyRouter
      .route("/:_id/rate")
      .post(
        this.authController.authenticate,
        this.propertyController.addPropertyRating
      );

    this.propertyRouter
      .route("/:_id/rate")
      .get(this.propertyController.getReviewsAndRating);

    //views of properties
    this.propertyRouter
      .route("/:_id/view")
      .post(
        this.authController.getUserId,
        this.propertyController.addPropertyViews
      );
  }
}
