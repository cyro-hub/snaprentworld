import mongoose, { Schema, Document } from "mongoose";

export enum PropertyStep {
  CATEGORY = "category",
  ABOUT = "about",
  INTERIOR = "interior",
  FINANCIAL = "financial",
  LOCATION = "location",
  ESSENTIALS = "essentials",
  FACILITIES = "facilities",
  FEATURES = "features",
  RULES = "rules",
  CONTACT = "contact",
  IMAGES = "images",
  VIDEO = "video",
}

export interface PropertyDraftDocument extends Document {
  userId: mongoose.Types.ObjectId;
  step: PropertyStep;
  data: Record<string, any>;
  completed: boolean;
  updatedAt: Date;
}

const PropertyDraftSchema = new Schema<PropertyDraftDocument>(
  {
    userId: {
      type: Schema.Types.ObjectId,
      required: true,
      ref: "User",
    },

    step: {
      type: String,
      enum: Object.values(PropertyStep),
      default: PropertyStep.CATEGORY,
    },

    data: { type: Object, default: {} },

    completed: { type: Boolean, default: false },
  },
  { timestamps: true }
);

export const PropertyDraft =
  mongoose.models.PropertyDraft ||
  mongoose.model<PropertyDraftDocument>("Property_draft", PropertyDraftSchema);
