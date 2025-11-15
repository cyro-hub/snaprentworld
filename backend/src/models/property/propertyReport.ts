import mongoose, { Schema, Document, Types, Model } from "mongoose";

export interface PropertyReportDocument extends Document {
  propertyId: Types.ObjectId;
  userId?: Types.ObjectId;
  ip?: string;
  reason: string;
  createdAt: Date;
}

const PropertyReportSchema: Schema<PropertyReportDocument> = new Schema(
  {
    propertyId: {
      type: Schema.Types.ObjectId,
      ref: "Property",
      required: [true, "Property ID is required"],
    },
    userId: {
      type: Schema.Types.ObjectId,
      ref: "User",
    },
    reason: {
      type: String,
      required: [true, "Reason for report is required"],
      trim: true,
      minlength: [5, "Reason must be at least 5 characters"],
      maxlength: [500, "Reason cannot exceed 500 characters"],
    },
    ip: {
      type: String,
      trim: true,
    },
    createdAt: { type: Date, default: Date.now },
  },
  { timestamps: true }
);

// Indexes
PropertyReportSchema.index({ propertyId: 1, userId: 1, ip: 1 });
PropertyReportSchema.index({ propertyId: 1 });

export const PropertyReport: Model<PropertyReportDocument> =
  mongoose.models.PropertyReport ||
  mongoose.model<PropertyReportDocument>(
    "Property_report",
    PropertyReportSchema
  );
