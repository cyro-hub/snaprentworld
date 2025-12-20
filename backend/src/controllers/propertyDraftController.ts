import { Request, Response, NextFunction } from "express";
import ResponseManager from "../managers/responseManager";
import ErrorManager from "../managers/errorManager";
import { injectable } from "tsyringe";
import { PropertyDraftServices } from "../services/property/propertyDraftService";

@injectable()
export default class PropertyDraftController {
  constructor(
    private readonly asyncHandler: ErrorManager,
    private propertyDraftService: PropertyDraftServices,
    private responseManager: ResponseManager
  ) {}

  saveDraft = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const step = req.body.step;
      const data = req.body.data as Record<string, any>;

      const draft = await this.propertyDraftService.saveDraft(
        userId,
        step,
        data
      );

      return this.responseManager
        .success("Property saved to draft successfully", draft)
        .send(res);
    }
  );

  getActiveDraft = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const draft = await this.propertyDraftService.getActiveDraft(userId);

      return this.responseManager.success("Successfully", draft).send(res);
    }
  );
}
