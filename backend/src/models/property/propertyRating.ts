import mongoose, { Schema, Document, Types, Model } from "mongoose";

export interface PropertyRatingDocument extends Document {
  propertyId: Types.ObjectId;
  userId: Types.ObjectId;
  stars: number;
  comment?: string;
  createdAt: Date;
}

const PropertyRatingSchema: Schema<PropertyRatingDocument> = new Schema(
  {
    propertyId: {
      type: Schema.Types.ObjectId,
      ref: "Property",
      required: [true, "Property ID is required"],
    },
    userId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      required: [true, "User ID is required"],
    },
    stars: {
      type: Number,
      required: [true, "Star rating is required"],
      min: [1, "Minimum rating is 1"],
      max: [5, "Maximum rating is 5"],
    },
    comment: {
      type: String,
      trim: true,
      maxlength: [500, "Comment cannot exceed 500 characters"],
    },
    createdAt: { type: Date, default: Date.now },
  },
  { timestamps: true }
);

// Indexes
PropertyRatingSchema.index({ propertyId: 1, createdAt: -1 });
PropertyRatingSchema.index({ propertyId: 1, userId: 1 }, { unique: true });
PropertyRatingSchema.index({ stars: 1 });

export const PropertyRating: Model<PropertyRatingDocument> =
  mongoose.models.PropertyRating ||
  mongoose.model<PropertyRatingDocument>(
    "Property_rating",
    PropertyRatingSchema
  );
