import mongoose, { Schema, Model, Document, Types } from "mongoose";
import { ReactionType, ReactionTypes } from "../../types/reactionType";

export interface CommentReactionDocument extends Document {
  userId: Types.ObjectId;
  commentId: Types.ObjectId;
  reactionType: ReactionType;
  createdAt: Date;
  updatedAt: Date;
}

const CommentReactionSchema: Schema<CommentReactionDocument> = new Schema(
  {
    userId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      required: [true, "User ID is required"],
    },
    commentId: {
      type: Schema.Types.ObjectId,
      ref: "Comment",
      required: [true, "Comment ID is required"],
    },
    reactionType: {
      type: String,
      enum: {
        values: Object.values(ReactionTypes),
        message:
          "Reaction type must be one of: " +
          Object.values(ReactionTypes).join(", "),
      },
      required: [true, "Reaction type is required"],
    },
  },
  {
    timestamps: true,
  }
);

// Ensure a user can react only once per comment
CommentReactionSchema.index({ userId: 1, commentId: 1 }, { unique: true });

export const CommentReaction: Model<CommentReactionDocument> =
  mongoose.model<CommentReactionDocument>(
    "CommentReaction",
    CommentReactionSchema
  );
