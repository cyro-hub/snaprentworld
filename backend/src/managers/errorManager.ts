import { injectable } from "tsyringe";
import { NextFunction, Request, Response } from "express-serve-static-core";
import { MongoServerError } from "mongodb";
import ResponseManager from "./responseManager";
import logger from "./loggerManager";
import mongoose from "mongoose";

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

  private handleMongooseValidation(error: mongoose.Error.ValidationError) {
    const firstError = Object.values(error.errors)[0];

    if (!firstError) {
      return this.responseManager.error(
        "Oops! Something is wrong with your data"
      );
    }

    const path =
      firstError.path?.charAt(0).toUpperCase() + firstError.path?.slice(1);
    const kind = firstError.kind;
    const props: any =
      "properties" in firstError ? (firstError as any).properties : {};

    let message: string;

    switch (kind) {
      case "required":
        message = `${path} is required`;
        break;
      case "minlength":
        message = `${path} is shorter than the minimum allowed length (${props?.minlength})`;
        break;
      case "maxlength":
        message = `${path} is longer than the maximum allowed length (${props?.maxlength})`;
        break;
      case "min":
        message = `${path} is less than the minimum allowed value (${props?.min})`;
        break;
      case "max":
        message = `${path} is greater than the maximum allowed value (${props?.max})`;
        break;
      default:
        message = `${path} is invalid`;
    }

    return this.responseManager.error(message);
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
        if (process.env.NODE_ENV == "development") {
          // console.log(error);
        } else {
          logger.error(error);
        }

        if ((error as Error).name === "CastError") {
          return this.responseManager.error("Invalid ID format").send(res, 400);
        }

        if (error instanceof MongoServerError && error.code === 11000) {
          return this.handleDuplicate(error).send(res, 409);
        }

        if (error instanceof mongoose.Error.ValidationError) {
          return this.handleMongooseValidation(error).send(res, 400);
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
