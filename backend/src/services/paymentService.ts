import { injectable } from "tsyringe";
import { Services } from "./services";
import { Token, TokenDocument } from "../models/token";

@injectable()
export class PaymentService extends Services<TokenDocument> {
  constructor() {
    super(Token);
  }
    
    
}
