import { Schema, Types, model } from "mongoose";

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
    userId: { type: Schema.Types.ObjectId, ref: "User", required: true },
    totalPurchased: { type: Number, default: 0 },
    usedQuantity: { type: Number, default: 0 },
    balance: { type: Number, default: 0 },
    purchases: [
      {
        xReferenceId: { type: String, required: true, unique: true },
        quantity: { type: Number, required: true },
        status: {
          type: String,
          enum: ["paid", "unpaid", "refunded"],
          default: "paid",
        },
      },
    ],
  },
  { timestamps: true }
);

TokenSchema.pre("save", function (next) {
  this.balance = this.totalPurchased - this.usedQuantity;
  next();
});

export const Token = model<TokenDocument>("Token", TokenSchema);
