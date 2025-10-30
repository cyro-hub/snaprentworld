import mongoose, { Schema, Model, Document, Types } from "mongoose";
import { ReactionType } from "../../types/reactionType";

export interface CommentDocument extends Document {
  propertyId: Schema.Types.ObjectId;
  userId: Types.ObjectId;
  text: string;
  parentId?: Schema.Types.ObjectId;
  parentUserId?: Types.ObjectId;
  likeCount: number;
  dislikeCount: number;
  user?: {
    fullName: string;
    image: string;
  };
  parentUser?: {
    fullName: string;
  };
  createdAt: Date;
  updatedAt: Date;
}

export interface PopulatedComment extends CommentDocument {
  user: {
    fullName: string;
    image: string;
  };
  parentUser?: {
    fullName: string;
  };
}

export interface ClientComment extends PopulatedComment {
  userReaction: ReactionType | "NONE";
  likeCount: number;
  dislikeCount: number;
  replies: ClientComment[];
}

const CommentSchema: Schema<CommentDocument> = new Schema(
  {
    propertyId: {
      type: Schema.Types.ObjectId,
      ref: "Property",
      required: true,
    },
    userId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },
    text: {
      type: String,
      required: true,
      trim: true,
    },
    parentId: {
      type: Schema.Types.ObjectId,
      ref: "Comment",
      default: null,
    },
    parentUserId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      default: null,
    },
    likeCount: {
      type: Number,
      default: 0,
    },
    dislikeCount: {
      type: Number,
      default: 0,
    },
  },
  {
    timestamps: true,
    collection: "comments",
  }
);

CommentSchema.virtual("user", {
  ref: "User",
  localField: "userId",
  foreignField: "_id",
  justOne: true,
  options: { select: "fullName image" },
});

CommentSchema.virtual("parentUser", {
  ref: "User",
  localField: "parentUserId",
  foreignField: "_id",
  justOne: true,
  options: { select: "fullName" },
});

export const Comment: Model<CommentDocument> = mongoose.model<CommentDocument>(
  "Comment",
  CommentSchema
);
