import { injectable } from "tsyringe";
import mongoose, { Model, Types } from "mongoose";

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
      throw new Error(`${this.getModelName()} not found.`);
    }

    return doc;
  };

  getDocs = async (args: Partial<T>) => {
    const docs = await this.model.find(args);

    return docs;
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
      throw new Error(`Invalid ID.`);
    }

    return new Types.ObjectId(id);
  };

  private getModelName(): string {
    return this.model.modelName;
  }
}
