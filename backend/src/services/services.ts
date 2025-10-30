import { injectable } from "tsyringe";
import mongoose, { Model, Types } from "mongoose";
import CustomError, { ValidationErrorDetails } from "../models/utils/error";
import { plainToInstance } from "class-transformer";
import { validate } from "class-validator";

@injectable()
export class Services<T> {
  protected message: string = "No message provided.";
  protected data: Partial<T> = {};
  protected model: Model<T>;

  constructor(model: Model<T>) {
    this.model = model;
  }

  createDoc = async (args: Partial<T>) => {
    const newDoc = new this.model(args);

    await newDoc.save();

    return newDoc;
  };

  getDoc = async (args: Partial<T>) => {
    const doc = await this.model.findOne(args);

    if (!doc) {
      throw new CustomError(`${this.getModelName()} not found.`, {
        statusCode: 404,
      });
    }

    return doc;
  };

  getDocs = async (args: Partial<T>) => {
    const docs = await this.model.find(args);

    return docs;
  };

  validateInput = async <U extends object>(dtoClass: new () => U, args: U) => {
    const createDto = plainToInstance(dtoClass, args);

    const errors = await validate(createDto);

    if (errors.length > 0) {
      const validationErrors: ValidationErrorDetails[] = errors.map(
        (error) => ({
          field: error.property,
          messages: Object.values(error.constraints || {}),
        })
      );

      throw new CustomError("Validation failed.", {
        statusCode: 400,
        validationError: validationErrors,
      });
    }

    return;
  };

  maskName(fullName: string): string {
    if (!fullName) return "Anonymous";

    const parts = fullName.split(" ");
    return parts
      .map((part) => {
        if (part.length <= 2) return part[0] + "*"; // very short names
        const visible = part.slice(0, 2); // first 2 chars visible
        const hidden = "*".repeat(Math.max(part.length - 2, 1));
        return visible + hidden;
      })
      .join(" ");
  }

  protected validateObjectId = (id: string) => {
    if (!mongoose.Types.ObjectId.isValid(id)) {
      throw new CustomError(`Invalid ID.`, {
        statusCode: 400,
      });
    }

    return new Types.ObjectId(id);
  };

  private getModelName(): string {
    return this.model.modelName;
  }
}
