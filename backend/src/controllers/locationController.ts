import { injectable } from "tsyringe";
import { NextFunction, Request, Response } from "express-serve-static-core";
import ResponseManager from "../managers/responseManager";
import ErrorManager from "../managers/errorManager";
import { LocationServices } from "../services/locationService";

@injectable()
export default class LocationController {
  constructor(
    private readonly asyncHandler: ErrorManager,
    private locationService: LocationServices,
    private responseManager: ResponseManager
  ) {}

  getCitiesOfACountry = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const result = await this.locationService.getCitiesOfACountry(
        (req.query.country as string) || null
      );

      return this.responseManager
        .success("Towns fetched successfully", result.cities, result.pagination)
        .send(res, 200);
    }
  );
}
