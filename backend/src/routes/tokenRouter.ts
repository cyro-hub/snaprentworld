import { Router } from "express";
import { injectable } from "tsyringe";
import TokenController from "../controllers/tokenController";
import AuthController from "../controllers/authController";

@injectable()
export default class TokenRouter {
  public tokenRouter: Router;
  constructor(
    private tokenController: TokenController,
    private authController: AuthController
  ) {
    this.tokenRouter = Router();
    this.initRoutes();
  }

  private initRoutes(): void {
    this.tokenRouter
      .route("/verity")
      .post(
        this.authController.authenticate,
        this.tokenController.verifyPurchase
      );
    this.tokenRouter
      .route("/available")
      .get(
        this.authController.authenticate,
        this.tokenController.getAvailableTokens
      );
  }
}
