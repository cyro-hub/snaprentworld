import { Router } from "express";
import { injectable } from "tsyringe";
import UtilsController from "../controllers/utiliseController";

@injectable()
export default class UtilsRouter {
  public exchangeRateRouter: Router;
  constructor(private utilsController: UtilsController) {
    this.exchangeRateRouter = Router();
    this.initRoutes();
  }

  private initRoutes(): void {
    this.exchangeRateRouter.get(
      "/current/exchange-rate",
      this.utilsController.getLatestRates
    );

    this.exchangeRateRouter.get(
      "/current/exchange-rate/specific",
      this.utilsController.getSpecificCountryRates
    );

    this.exchangeRateRouter.get("/places", this.utilsController.getCities);
  }
}
