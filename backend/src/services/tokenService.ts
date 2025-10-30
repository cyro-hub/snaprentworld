import { injectable } from "tsyringe";
import { Services } from "./services";
import { Token, TokenDocument } from "../models/token";
import { ClientSession, Types } from "mongoose";

@injectable()
export class TokenServices extends Services<TokenDocument> {
  constructor() {
    super(Token);
  }

  async addPurchase(
    userId: string,
    xReferenceId: string,
    quantity: number,
    session?: ClientSession
  ): Promise<void> {
    const existing = await this.model
      .findOne({ userId })
      .session(session || null);

    if (existing) {
      const alreadyExists = existing.purchases.some(
        (p) => p.xReferenceId === xReferenceId
      );
      if (alreadyExists) return;

      existing.totalPurchased += quantity;
      existing.balance = existing.totalPurchased - existing.usedQuantity;
      existing.purchases.push({
        xReferenceId,
        quantity,
        status: "paid",
      });

      await existing.save({ session });
    } else {
      await this.model.create(
        [
          {
            userId,
            totalPurchased: quantity,
            usedQuantity: 0,
            balance: quantity,
            purchases: [{ xReferenceId, quantity, status: "paid" }],
          },
        ],
        { session }
      );
    }
  }

  async getAvailableTokens(userId: string): Promise<number> {
    const validatedUserId = this.validateObjectId(userId);

    const userTokens = await this.model
      .findOne({ validatedUserId })
      .select("balance")
      .lean();

    return userTokens?.balance ?? 0;
  }
}
