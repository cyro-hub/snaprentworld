import mongoose, { Schema, Types } from "mongoose";

export interface PropertyReportDocument {
  _id: Types.ObjectId;
  propertyId: Types.ObjectId;
  userId: Types.ObjectId;
  ip: string;
  reason: string;
  createdAt: Date;
}

const PropertyReportSchema = new Schema<PropertyReportDocument>({
  propertyId: { type: Schema.Types.ObjectId, ref: "Property", required: true },
  userId: { type: Schema.Types.ObjectId, ref: "User" },
  reason: { type: String, required: true },
  ip: { type: String },
  createdAt: { type: Date, default: Date.now },
});

PropertyReportSchema.index({ propertyId: 1, userId: 1, ip: 1 });

PropertyReportSchema.index({ propertyId: 1 });

export const PropertyReport = mongoose.model<PropertyReportDocument>(
  "Property_report",
  PropertyReportSchema
);
