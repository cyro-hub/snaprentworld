import { inject, injectable } from "tsyringe";
import { NextFunction, Request, Response } from "express-serve-static-core";
import { TokenServices } from "../services/tokenService";
import ResponseManager from "../managers/responseManager";
import ErrorManager from "../managers/errorManager";
import { getGoogleAccessToken } from "../config/inAppAuth";
import axios from "axios";

@injectable()
export default class TokenController {
  constructor(
    private readonly asyncHandler: ErrorManager,
    private tokenService: TokenServices,
    private responseManager: ResponseManager
  ) {}

  verifyPurchase = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const { purchaseToken, productId, xReferenceId } = req.body;

      if (!userId || !purchaseToken || !productId || !xReferenceId) {
        return this.responseManager
          .success("Missing required fields.")
          .send(res, 400);
      }

      const accessToken = await getGoogleAccessToken();

      const response = await axios.get(
        `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${process.env.PACKAGE_NAME}/purchases/products/${productId}/tokens/${purchaseToken}`,
        {
          headers: { Authorization: `Bearer ${accessToken}` },
        }
      );

      const data = response.data;

      if (data.purchaseState !== 0) {
        return res
          .status(400)
          .json({ message: "Invalid or unconfirmed purchase" });
      }

      const quantity =
        productId === "token_pack_1"
          ? 5
          : productId === "token_pack_2"
          ? 15
          : 30;

      await this.tokenService.addPurchase(userId, xReferenceId, quantity);

      return this.responseManager.success("Token added successfully").send(res);
    }
  );

  getAvailableTokens = this.asyncHandler.handler(
    async (req: Request, res: Response, next: NextFunction) => {
      const userId = (req.user as any)?._id;

      const balance = await this.tokenService.getAvailableTokens(userId);

      return this.responseManager.success("Success!", { balance });
    }
  );
}
