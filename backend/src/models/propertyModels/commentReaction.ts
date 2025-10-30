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
      required: true,
    },
    commentId: {
      type: Schema.Types.ObjectId,
      ref: "Comment",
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

CommentReactionSchema.index({ userId: 1, commentId: 1 }, { unique: true });

export const CommentReaction: Model<CommentReactionDocument> =
  mongoose.model<CommentReactionDocument>(
    "Comment_reaction",
    CommentReactionSchema
  );
