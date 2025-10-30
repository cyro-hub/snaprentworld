import { injectable } from "tsyringe";
import { NextFunction, Request, Response } from "express-serve-static-core";
import ResponseManager from "../managers/responseManager";
import { PlaceServices } from "../services/placeService";
import ErrorManager from "../managers/errorManager";
import ExchangeRateService from "../services/exchangeRateService";

@injectable()
export default class UtilsController {
  constructor(
    private readonly asyncHandler: ErrorManager,
    private exchangeRateService: ExchangeRateService,
    private placeService: PlaceServices,
    private responseManager: ResponseManager
  ) {}

  getLatestRates = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const rates = await this.exchangeRateService.getLatestRates();

      if (!rates)
        return this.responseManager
          .error("No exchange rate available.")
          .send(res, 400);

      return this.responseManager
        .success("Successful.", rates.quotes, {
          source: rates.source,
        })
        .send(res);
    }
  );

  getSpecificCountryRates = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const { country } = req.query;

      const qoute = await this.exchangeRateService.getSpecificCountryRates(
        country?.toString() || ""
      );

      if (!qoute)
        return this.responseManager
          .error("No exchange qoute available.")
          .send(res, 400);

      return this.responseManager.success("Successful.", qoute).send(res);
    }
  );

  getCities = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const country = req.query.country as string;

      const cities = await this.placeService.getCities(country);

      return this.responseManager
        .success("Successful.", cities.cities, cities.pagination)
        .send(res);
    }
  );
}
