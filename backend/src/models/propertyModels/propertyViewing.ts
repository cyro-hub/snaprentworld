import mongoose, { Schema, Types } from "mongoose";

export interface PropertyViewingDocument {
  _id: Types.ObjectId;
  propertyId: Types.ObjectId;
  userId?: Types.ObjectId;
  ip?: string;
  viewedAt: Date;
}

const PropertyViewingSchema = new Schema<PropertyViewingDocument>({
  propertyId: { type: Schema.Types.ObjectId, ref: "Property", required: true },
  userId: { type: Schema.Types.ObjectId, ref: "User" },
  ip: { type: String },
  viewedAt: { type: Date, default: Date.now },
});

PropertyViewingSchema.index({ propertyId: 1, userId: 1 });
PropertyViewingSchema.index({ propertyId: 1, ip: 1 });

export const PropertyViewing = mongoose.model(
  "Property_viewing",
  PropertyViewingSchema
);
