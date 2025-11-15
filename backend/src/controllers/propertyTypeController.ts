import { injectable } from "tsyringe";
import { Request, Response, NextFunction } from "express-serve-static-core";
import ResponseManager from "../managers/responseManager";
import ErrorManager from "../managers/errorManager";
import { PropertyTypeServices } from "../services/property/propertyTypeService";

@injectable()
export default class PropertyTypeController {
  constructor(
    private readonly asyncHandler: ErrorManager,
    private readonly propertyTypeService: PropertyTypeServices,
    private readonly responseManager: ResponseManager
  ) {}

  createType = this.asyncHandler.handler(
    async (req: Request, res: Response, _next: NextFunction) => {
      const { name, subtypes } = req.body;

      const newType = await this.propertyTypeService.addType(name, subtypes);
      return this.responseManager
        .success("Property type created successfully", newType)
        .send(res);
    }
  );

  addSubtype = this.asyncHandler.handler(
    async (req: Request, res: Response, _next: NextFunction) => {
      const { typeId } = req.params;
      const { name } = req.body;

      const updatedType = await this.propertyTypeService.addSubtype(
        typeId,
        name
      );

      return this.responseManager
        .success("Subtype added successfully", updatedType)
        .send(res);
    }
  );

  getActiveTypes = this.asyncHandler.handler(
    async (_req: Request, res: Response, _next: NextFunction) => {
      const types = await this.propertyTypeService.getActiveTypes();

      return this.responseManager
        .success("Active property types fetched successfully", types)
        .send(res);
    }
  );

  getTypeById = this.asyncHandler.handler(
    async (req: Request, res: Response, _next: NextFunction) => {
      const { id } = req.params;

      const type = await this.propertyTypeService.getTypeById(id);

      return this.responseManager
        .success("Property type fetched successfully", type)
        .send(res);
    }
  );

  //   deactivateSubtype = this.asyncHandler.handler(
  //     async (req: Request, res: Response, _next: NextFunction) => {
  //       const { typeId, subtypeId } = req.params;

  //       const updated = await this.propertyTypeService.deactivateSubtype(
  //         typeId,
  //         subtypeId
  //       );

  //       return this.responseManager
  //         .success("Subtype deactivated successfully", updated)
  //         .send(res);
  //     }
  //   );

  removeSubtype = this.asyncHandler.handler(
    async (req: Request, res: Response, _next: NextFunction) => {
      const { typeId, subtypeId } = req.params;

      const updated = await this.propertyTypeService.removeSubtype(
        typeId,
        subtypeId
      );

      return this.responseManager
        .success("Subtype removed successfully", updated)
        .send(res);
    }
  );
}
