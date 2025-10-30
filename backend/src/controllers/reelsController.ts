import { injectable } from "tsyringe";
import { NextFunction, Request, Response } from "express-serve-static-core";
import ResponseManager from "../managers/responseManager";
import { PropertyReelsServices } from "../services/property/propertyReelsService";
import ErrorManager from "../managers/errorManager";

@injectable()
export default class ReelsController {
  constructor(
    private readonly asyncHandler: ErrorManager,
    private propertyReelsService: PropertyReelsServices,
    private responseManager: ResponseManager
  ) {}

  getReels = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const limit = Number(req.query.limit) || 10;
      const page = Number(req.query.page) || 1;

      const userId = (req.user as any)?._id;

      const ip = req?.ip;

      const query = {
        ...req.query,
        limit: limit,
        page: page,
      };

      const results = await this.propertyReelsService.getReels(
        query,
        userId,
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

  addComment = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;
      const { _id } = req.params;
      const { text, parentId, parentUserId } = req.body;

      if (!text) {
        return this.responseManager.error("Comment is required").send(res, 400);
      }

      const review = await this.propertyReelsService.addComment(
        _id,
        userId,
        text,
        parentId,
        parentUserId
      );

      return this.responseManager
        .success("Your comment has been submitted.", review)
        .send(res);
    }
  );

  getComments = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const { _id } = req.params;
      const userId = (req.user as any)?._id;

      const page = req.query.page ? Number(req.query.page) : undefined;

      const result = await this.propertyReelsService.getComments(
        _id,
        page,
        userId
      );

      return this.responseManager
        .success("Successful.", result.comments, result.pagination)
        .send(res);
    }
  );

  addCommentReaction = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const { _commentId } = req.params;
      const userId = (req.user as any)?._id;

      const { reactionType } = req.body;

      const page = req.query.page ? Number(req.query.page) : undefined;

      const result = await this.propertyReelsService.addCommentReaction(
        _commentId,
        userId,
        reactionType
      );

      return this.responseManager.success("Successful.", result).send(res);
    }
  );

  addReactionToProperty = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const { _propertyId } = req.params;
      const userId = (req.user as any)?._id;

      const { reactionType } = req.body;

      const page = req.query.page ? Number(req.query.page) : undefined;

      const result = await this.propertyReelsService.addReactionToProperty(
        _propertyId,
        userId,
        reactionType
      );

      return this.responseManager.success("Successful.", result).send(res);
    }
  );
}
