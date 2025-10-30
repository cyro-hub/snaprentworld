import { injectable } from "tsyringe";
import { Services } from "../services";
import {
  PropertyViewing,
  PropertyViewingDocument,
} from "../../models/propertyModels/propertyViewing";
import { Types } from "mongoose";
import { Property } from "../../models/propertyModels/property";

@injectable()
export class PropertyViewingServices extends Services<PropertyViewingDocument> {
  constructor() {
    super(PropertyViewing);
  }

  public addPropertyViews = async (
    _id: string,
    userId?: string,
    ip?: string
  ) => {

    const propertyId = this.validateObjectId(_id);


    const property = await Property.findById(propertyId, { _id: 1 });

    if (!property) {
      throw new Error("Property not found");
    }

    const query: any = { propertyId };
    if (userId) {
      query.userId = new Types.ObjectId(userId);
    } else if (ip) {
      query.ip = ip;
    }

    const viewing = await this.model.findOneAndUpdate(
      query,
      { $set: { viewedAt: new Date() } },
      { upsert: true, new: false }
    );

    if (!viewing) {
      await Property.updateOne({ _id: propertyId }, { $inc: { viewCount: 1 } });
    }

    return { success: true };
  };
}
