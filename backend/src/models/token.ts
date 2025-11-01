import { Schema, Types, model, Document } from "mongoose";

export interface TokenDocument extends Document {
  _id: string;
  userId: Types.ObjectId;
  totalPurchased: number;
  usedQuantity: number;
  balance: number;
  purchases: {
    xReferenceId: string;
    quantity: number;
    status: "paid" | "unpaid" | "refunded";
  }[];
}

const TokenSchema = new Schema<TokenDocument>(
  {
    userId: {
      type: Schema.Types.ObjectId,
      ref: "User",
      required: [true, "User ID is required"],
    },
    totalPurchased: {
      type: Number,
      default: 0,
      min: [0, "totalPurchased cannot be negative"],
    },
    usedQuantity: {
      type: Number,
      default: 0,
      min: [0, "usedQuantity cannot be negative"],
    },
    balance: {
      type: Number,
      default: 0,
      min: [0, "balance cannot be negative"],
    },
    purchases: [
      {
        xReferenceId: {
          type: String,
          required: [true, "xReferenceId is required"],
          unique: true,
        },
        quantity: {
          type: Number,
          required: [true, "Quantity is required"],
          min: [1, "Quantity must be at least 1"],
        },
        status: {
          type: String,
          enum: {
            values: ["paid", "unpaid", "refunded"],
            message: "Status must be 'paid', 'unpaid' or 'refunded'",
          },
          default: "paid",
        },
      },
    ],
  },
  { timestamps: true }
);

TokenSchema.pre("save", function (next) {
  this.balance = this.totalPurchased - this.usedQuantity;
  if (this.balance < 0) this.balance = 0;
  next();
});

export const Token = model<TokenDocument>("Token", TokenSchema);
