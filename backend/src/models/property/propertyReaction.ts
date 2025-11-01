import mongoose, { Schema, Model, Document, Types } from "mongoose";
import { ReactionType, ReactionTypes } from "../../types/reactionType";

export interface PropertyReactionDocument extends Document {
  userId: Types.ObjectId;
  propertyId: Types.ObjectId;
  reactionType: ReactionType;
  createdAt: Date;
  updatedAt: Date;
}

const PropertyReactionSchema: Schema<PropertyReactionDocument> = new Schema(
  {
    userId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },
    propertyId: {
      type: Schema.Types.ObjectId,
      ref: "Property",
      required: true,
    },
    reactionType: {
      type: String,
      enum: Object.values(ReactionTypes),
      required: true,
    },
  },
  {
    timestamps: true,
  }
);

PropertyReactionSchema.index({ userId: 1, propertyId: 1 }, { unique: true });

export const PropertyReaction: Model<PropertyReactionDocument> =
  mongoose.model<PropertyReactionDocument>(
    "Property_reaction",
    PropertyReactionSchema
  );
