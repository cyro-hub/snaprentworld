import mongoose, { Schema, Model, Document, Types } from "mongoose";
import { ReactionType } from "../../types/reactionType";

export interface CommentDocument extends Document {
  propertyId: Types.ObjectId;
  userId: Types.ObjectId;
  text: string;
  parentId?: Types.ObjectId | null;
  parentUserId?: Types.ObjectId | null;
  likeCount: number;
  dislikeCount: number;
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
  replies: ClientComment[];
}

const CommentSchema: Schema<CommentDocument> = new Schema(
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
    text: {
      type: String,
      required: [true, "Comment text is required"],
      trim: true,
      minlength: [1, "Comment must have at least 1 character"],
      maxlength: [1000, "Comment cannot exceed 1000 characters"],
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
      min: [0, "likeCount cannot be negative"],
    },
    dislikeCount: {
      type: Number,
      default: 0,
      min: [0, "dislikeCount cannot be negative"],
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

CommentSchema.set("toJSON", { virtuals: true });
CommentSchema.set("toObject", { virtuals: true });

export const Comment: Model<CommentDocument> =
  mongoose.models.Comment ||
  mongoose.model<CommentDocument>("Comment", CommentSchema);
