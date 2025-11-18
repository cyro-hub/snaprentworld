import { injectable } from "tsyringe";
import { Services } from "../services";
import { ClientSession, Types } from "mongoose";
import {
  PropertyTypeDocument,
  PropertyTypeModel,
  PropertySubType,
} from "../../models/property/propertyType";

@injectable()
export class PropertyTypeServices extends Services<PropertyTypeDocument> {
  constructor() {
    super(PropertyTypeModel);
  }

  async addType(
    name: string,
    subtypes: string[] = [],
    session?: ClientSession
  ): Promise<PropertyTypeDocument> {
    const existing = await this.model
      .findOne({ name })
      .session(session || null);

    if (existing) throw new Error("Property type already exists");

    const created = await this.model.create(
      [
        {
          name,
          subtypes: subtypes.map((st) => ({ name: st, active: true })),
        },
      ],
      { session }
    );

    return created[0];
  }

  async addSubtype(
    typeId: string,
    subtypeName: string,
    session?: ClientSession
  ): Promise<PropertyTypeDocument> {
    const validatedTypeId = this.validateObjectId(typeId);

    const typeDoc = await this.model
      .findById(validatedTypeId)
      .session(session || null);
    if (!typeDoc) throw new Error("Property type not found");

    const exists = typeDoc.subtypes.some(
      (s) => s.name.toLowerCase() === subtypeName.toLowerCase()
    );
    if (exists) throw new Error("Subtype already exists");

    typeDoc.subtypes.push({
      name: subtypeName,
      active: true,
    } as PropertySubType);
    await typeDoc.save({ session });

    return typeDoc;
  }

  async getActiveTypes(): Promise<PropertyTypeDocument[]> {
    return this.model
      .aggregate([
        { $match: { active: true } },
        {
          $project: {
            id: { $toString: "$_id" }, // convert to string
            _id: 0,
            name: 1,
            active: 1,
            subtypes: {
              $map: {
                input: {
                  $filter: {
                    input: "$subtypes",
                    as: "sub",
                    cond: { $eq: ["$$sub.active", true] },
                  },
                },
                as: "sub",
                in: {
                  id: { $toString: "$$sub._id" }, // convert subtype id to string
                  name: "$$sub.name",
                },
              },
            },
          },
        },
      ])
      .exec();
  }

  async getTypeById(typeId: string): Promise<PropertyTypeDocument | null> {
    const validatedTypeId = this.validateObjectId(typeId);
    return this.model.findById(validatedTypeId).lean();
  }

  //   async deactivateSubtype(
  //     typeId: string,
  //     subtypeId: string,
  //     session?: ClientSession
  //   ): Promise<PropertyTypeDocument> {
  //     const validatedTypeId = this.validateObjectId(typeId);
  //     const validatedSubtypeId = new Types.ObjectId(subtypeId);

  //     const typeDoc = await this.model
  //       .findById(validatedTypeId)
  //       .session(session || null);
  //     if (!typeDoc) throw new Error("Property type not found");

  //     const subtype = typeDoc.subtypes.id(validatedSubtypeId);
  //     if (!subtype) throw new Error("Subtype not found");

  //     subtype.active = false;
  //     await typeDoc.save({ session });

  //     return typeDoc;
  //   }

  async removeSubtype(
    typeId: string,
    subtypeId: string,
    session?: ClientSession
  ): Promise<PropertyTypeDocument> {
    const validatedTypeId = this.validateObjectId(typeId);
    const validatedSubtypeId = new Types.ObjectId(subtypeId);

    const typeDoc = await this.model
      .findById(validatedTypeId)
      .session(session || null);
    if (!typeDoc) throw new Error("Property type not found");

    typeDoc.subtypes = typeDoc.subtypes.filter(
      (s) => !s._id?.equals(validatedSubtypeId)
    );

    await typeDoc.save({ session });
    return typeDoc;
  }
}
