"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.Token = void 0;
const mongoose_1 = require("mongoose");
const TokenSchema = new mongoose_1.Schema({
    userId: { type: mongoose_1.Schema.Types.ObjectId, ref: "User", required: true },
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
}, { timestamps: true });
TokenSchema.pre("save", function (next) {
    this.balance = this.totalPurchased - this.usedQuantity;
    next();
});
exports.Token = (0, mongoose_1.model)("Token", TokenSchema);
