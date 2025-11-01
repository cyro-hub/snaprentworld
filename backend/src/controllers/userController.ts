import { injectable } from "tsyringe";
import { NextFunction, Request, Response } from "express-serve-static-core";
import { UserServices } from "../services/userService";
import ResponseManager from "../managers/responseManager";
import ErrorManager from "../managers/errorManager";

@injectable()
export default class UserController {
  constructor(
    private readonly asyncHandler: ErrorManager,
    private userService: UserServices,
    private responseManager: ResponseManager
  ) {}

  getUser = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const user = await this.userService.getUser(userId);

      return this.responseManager
        .success("user fetched successfully", user)
        .send(res, 200); // Build query object
    }
  );

  updateUser = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const updatedUser = await this.userService.updateUser(userId, req.body);

      return this.responseManager
        .success("Updated user fetched successfully", updatedUser)
        .send(res, 200);
    }
  );
}
