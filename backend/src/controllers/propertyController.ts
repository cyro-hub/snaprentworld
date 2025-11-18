import { injectable } from "tsyringe";
import { NextFunction, Request, Response } from "express-serve-static-core";
import { PropertyServices } from "../services/property/propertyService";
import ResponseManager from "../managers/responseManager";
import { PropertyViewingServices } from "../services/property/propertyViewingService";
import { PropertyRatingServices } from "../services/property/propertyRatingService";
import { PropertyReportServices } from "../services/property/propertyReportingService";
import ErrorManager from "../managers/errorManager";

@injectable()
export default class PropertyController {
  constructor(
    private readonly asyncHandler: ErrorManager,
    private propertyService: PropertyServices,
    private propertyViewingService: PropertyViewingServices,
    private propertyRatingService: PropertyRatingServices,
    private propertyReportServices: PropertyReportServices,
    private responseManager: ResponseManager
  ) {}

  createProperty = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const newProperty = { ...req.body };

      const property = await this.propertyService.createProperty(
        newProperty,
        userId
      );

      return this.responseManager
        .success("Property created successfully", property)
        .send(res);
    }
  );

  updateProperty = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const property = await this.propertyService.updateProperty(
        req.params._id as string,
        req.body
      );
      return this.responseManager
        .success("Property updated successfully", property)
        .send(res);
    }
  );

  updateLastActivatedAt = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const property = await this.propertyService.updateLastActivatedAt(
        req.params._id as string,
        userId
      );

      return this.responseManager
        .success("Property updated successfully", property)
        .send(res);
    }
  );

  getProperty = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const property = await this.propertyService.getProperty(
        req.query._id as string
      );

      return this.responseManager
        .success("Property fetched successfully", property)
        .send(res, 200);
    }
  );

  getOwnersProperties = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const { type, status, to, from, limit, page } = req.query;

      const userId = (req.user as any)?._id;

      const parsedStatus = status ? (status as string) : undefined;

      const parsedFrom = from ? from : undefined;
      const parsedTo = to ? to : undefined;

      const query: any = {
        userId,
        page: Number(page) || 1,
        limit: Number(limit) || 10,
      };

      if (parsedStatus !== null) query.status = parsedStatus;
      if (type) query.type = type;
      if (parsedFrom) query.from = parsedFrom;
      if (parsedTo) query.to = parsedTo;

      const properties = await this.propertyService.getOwnersProperties(query);

      return this.responseManager
        .success(
          "Properties fetched successfully",
          properties?.data,
          properties?.pagination
        )
        .send(res);
    }
  );

  getNearByProperties = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const lon = parseFloat(req.query.lon as string);
      const lat = parseFloat(req.query.lat as string);

      const ip = req?.ip;

      if (isNaN(lat) || isNaN(lon)) {
        return this.responseManager
          .error("Valid latitude and longitude are required")
          .send(res, 400);
      }

      const properties = await this.propertyService.getNearByProperties(
        lat,
        lon,
        userId,
        ip
      );

      return this.responseManager
        .success("Property fetched successfully", properties)
        .send(res, 200);
    }
  );

  searchPropertiesWithFilters = this.asyncHandler.handler(
    async (req: Request, res: Response) => {
      const limit = Number(req.query.limit) || 10;
      const userId = (req.user as any)?._id;
      const ip = req.ip;

      const query = {
        ...req.query,
        ...req.body,
        limit,
        userId,
      };

      if (typeof query.subTypes === "string") {
        query.subTypes = query.subTypes.split(",");
      }

      const booleanKeys = [
        "waterAvailable",
        "electricity",
        "parking",
        "furnished",
        "internet",
        "airConditioning",
        "balcony",
        "ceilingFan",
        "tiledFloor",
        "negotiable",
      ];

      for (const key of booleanKeys) {
        if (query[key] === "true") query[key] = true;
        if (query[key] === "false") query[key] = false;
      }

      const results = await this.propertyService.searchPropertiesWithFilters(
        query,
        ip
      );

      return this.responseManager
        .success(
          "Properties fetched successfully",
          results?.data,
          results?.pagination
        )
        .send(res);
    }
  );

  searchPropertiesWithGeospatial = this.asyncHandler.handler(
    async (req: Request, res: Response) => {
      const { lon, lat, searchQuery, subTypes, proximity } = req.query;

      const userId = (req.user as any)?._id;
      const ip = req.ip;

      const longitude = lon ? parseFloat(lon as string) : undefined;
      const latitude = lat ? parseFloat(lat as string) : undefined;

      if (!longitude || !latitude || isNaN(longitude) || isNaN(latitude)) {
        return this.responseManager
          .error("Longitude and latitude are required and must be numbers")
          .send(res, 400);
      }

      let parsedSubTypes: string[] | undefined = undefined;

      if (typeof subTypes === "string" && subTypes.trim() !== "") {
        parsedSubTypes = subTypes.split(",").map((i) => i.trim());
      }

      const results = await this.propertyService.searchPropertiesWithGeospatial(
        {
          lng: longitude,
          lat: latitude,
          searchQuery: searchQuery as string | undefined,
          maxDistanceInMeters: proximity ? Number(proximity) : undefined,
          subTypes: parsedSubTypes,
          userId,
          ip,
        }
      );

      return this.responseManager
        .success("Properties fetched successfully", results)
        .send(res);
    }
  );

  getUniqueCities = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const towns = await this.propertyService.getUniqueCities(
        (req.query.country as string) || null
      );

      return this.responseManager
        .success("Towns fetched successfully", towns)
        .send(res, 200);
    }
  );

  getFavouriteProperties = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const ip = req?.ip;

      const favProperties = await this.propertyService.getFavouriteProperties(
        req.body.favIds,
        userId,
        ip
      );

      return this.responseManager
        .success("favProperties fetched successfully", favProperties)
        .send(res, 200);
    }
  );

  addPropertyReport = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;
      const { _id } = req.params;
      const { reason } = req.body;

      if (!reason) {
        return this.responseManager.error("Reason is required").send(res, 400);
      }

      await this.propertyReportServices.addPropertyReport(
        reason,
        _id,
        userId,
        req?.ip
      );

      return this.responseManager
        .success("Your report has been submitted.")
        .send(res);
    }
  );

  addPropertyRating = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;
      const { _id } = req.params;
      const { stars, comment } = req.body;

      if (!stars || !comment) {
        return this.responseManager.error("Comment is required").send(res, 400);
      }

      const review = await this.propertyRatingService.addPropertyRating(
        { stars, comment },
        _id,
        userId
      );

      return this.responseManager
        .success("Your review has been submitted.", review)
        .send(res);
    }
  );

  addPropertyViews = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;
      const { _id } = req.params;

      await this.propertyViewingService.addPropertyViews(_id, userId, req.ip);

      return this.responseManager.success("").send(res);
    }
  );

  getReviewsAndRating = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const { _id } = req.params;
      const limit = req.query.limit ? Number(req.query.limit) : undefined;
      const page = req.query.page ? Number(req.query.page) : undefined;

      const result = await this.propertyRatingService.getReviewsAndRating(
        _id,
        page,
        limit
      );

      return this.responseManager
        .success("Successful.", result.reviews, result.pagination)
        .send(res);
    }
  );

  uploadPropertyMedia = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const { propertyId, files } = req.body;

      const updatedProperty = await this.propertyService.uploadPropertyMedia({
        _id: propertyId,
        files,
      });

      return this.responseManager
        .success("Successful.", updatedProperty)
        .send(res);
    }
  );
}
