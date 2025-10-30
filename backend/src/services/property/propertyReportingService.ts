import { injectable } from "tsyringe";
import { Services } from "../services";
import { Property } from "../../models/propertyModels/property";
import {
  PropertyReport,
  PropertyReportDocument,
} from "../../models/propertyModels/propertyReport";

@injectable()
export class PropertyReportServices extends Services<PropertyReportDocument> {
  constructor() {
    super(PropertyReport);
  }

  public addPropertyReport = async (
    reason: string,
    _id: string,
    userId?: string,
    ip?: string
  ) => {
    const propertyId = this.validateObjectId(_id);

    const property = await Property.findById(propertyId, { _id: 1 });
    if (!property) {
      throw new Error("Property not found");
    }

    const filter: any = { propertyId };
    if (userId) {
      filter.userId = this.validateObjectId(userId);
    } else if (ip) {
      filter.ip = ip;
    } else {
      throw new Error("Either userId or IP must be provided");
    }

    const report = await this.model.findOneAndUpdate(
      filter,
      {
        $set: {
          reason,
          ip,
          userId: userId ? this.validateObjectId(userId) : undefined,
          createdAt: new Date(),
        },
      },
      { upsert: true, new: true }
    );

    const totalReports = await this.model.countDocuments({ propertyId });
    await Property.updateOne(
      { _id: propertyId },
      { $set: { reportCount: totalReports } }
    );

    return report;
  };
}
