import { injectable } from "tsyringe";
import { NextFunction, Request, Response } from "express-serve-static-core";
import { MongoServerError } from "mongodb";
import ResponseManager from "./responseManager";
import logger from "./loggerManager";

@injectable()
export default class ErrorManager {
  constructor(private responseManager: ResponseManager) {
    this.handler = this.handler.bind(this);
  }

  private handleDuplicate(error: MongoServerError) {
    const message = error.errmsg || error.message || "";
    const collectionRegex = /collection:\s*(\S+)/;
    const match = message.match(collectionRegex);
    const collection = match?.[1]?.split(".")[1] || "collection";

    if (error.keyValue) {
      const key = Object.keys(error.keyValue)[0];
      const value = error.keyValue[key];
      const customMessage =
        collection === "users"
          ? "Invalid user credentials."
          : `${value} already exists in ${collection}`;
      return this.responseManager.error(customMessage);
    }

    return this.responseManager.error("Duplicate key error occurred.");
  }

  private handleOtherError(error: Error) {
    return this.responseManager.error(error.message);
  }

  public handler(
    fn: (req: Request, res: Response, next: NextFunction) => Promise<any>
  ) {
    return async (req: Request, res: Response, next: NextFunction) => {
      try {
        await fn(req, res, next);
      } catch (error) {
        logger.error(error);

        if ((error as Error).name === "CastError") {
          return this.responseManager.error("Invalid ID format").send(res, 400);
        }

        if (error instanceof MongoServerError && error.code === 11000) {
          return this.handleDuplicate(error).send(res, 409);
        }

        if (error instanceof Error) {
          return this.handleOtherError(error).send(res, 500);
        }

        logger.error("Non-standard error:", error);
        return this.responseManager
          .error("Internal server error.")
          .send(res, 500);
      }
    };
  }
}
