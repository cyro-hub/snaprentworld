import mongoose, { Schema, Types } from "mongoose";

export interface PropertyRatingDocument {
  _id: Types.ObjectId;
  propertyId: Types.ObjectId;
  userId: Types.ObjectId;
  stars: number;
  comment?: string;
  createdAt: Date;
}

const PropertyRatingSchema = new Schema<PropertyRatingDocument>({
  propertyId: { type: Schema.Types.ObjectId, ref: "Property", required: true },
  userId: { type: Schema.Types.ObjectId, ref: "User", required: true },
  stars: { type: Number, required: true, min: 1, max: 5 },
  comment: { type: String },
  createdAt: { type: Date, default: Date.now },
});

PropertyRatingSchema.index({ propertyId: 1, createdAt: -1 });

PropertyRatingSchema.index({ propertyId: 1, userId: 1 }, { unique: true });

PropertyRatingSchema.index({ stars: 1 });

export const PropertyRating = mongoose.model(
  "Property_rating",
  PropertyRatingSchema
);
