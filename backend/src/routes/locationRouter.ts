import { Router } from "express";
import { injectable } from "tsyringe";
import AuthController from "../controllers/authController";
import LocationController from "../controllers/locationController";

@injectable()
export default class LocationRouter {
  public locationRouter: Router;
  constructor(
    private locationController: LocationController,
    private authController: AuthController
  ) {
    this.locationRouter = Router();
    this.initRoutes();
  }

  private initRoutes(): void {
    this.locationRouter
      .route("/cities")
      .get(this.locationController.getCitiesOfACountry);
  }
}
