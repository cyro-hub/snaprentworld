"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
var __awaiter = (this && this.__awaiter) || function (thisArg, _arguments, P, generator) {
    function adopt(value) { return value instanceof P ? value : new P(function (resolve) { resolve(value); }); }
    return new (P || (P = Promise))(function (resolve, reject) {
        function fulfilled(value) { try { step(generator.next(value)); } catch (e) { reject(e); } }
        function rejected(value) { try { step(generator["throw"](value)); } catch (e) { reject(e); } }
        function step(result) { result.done ? resolve(result.value) : adopt(result.value).then(fulfilled, rejected); }
        step((generator = generator.apply(thisArg, _arguments || [])).next());
    });
};
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const tsyringe_1 = require("tsyringe");
const tokenService_1 = require("../services/tokenService");
const responseManager_1 = __importDefault(require("../managers/responseManager"));
const errorManager_1 = __importDefault(require("../managers/errorManager"));
const inAppAuth_1 = require("../config/inAppAuth");
const axios_1 = __importDefault(require("axios"));
let TokenController = class TokenController {
    constructor(asyncHandler, tokenService, responseManager) {
        this.asyncHandler = asyncHandler;
        this.tokenService = tokenService;
        this.responseManager = responseManager;
        this.verifyPurchase = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const { purchaseToken, productId, xReferenceId } = req.body;
            if (!userId || !purchaseToken || !productId || !xReferenceId) {
                return this.responseManager
                    .success("Missing required fields.")
                    .send(res, 400);
            }
            const accessToken = yield (0, inAppAuth_1.getGoogleAccessToken)();
            const response = yield axios_1.default.get(`https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${process.env.PACKAGE_NAME}/purchases/products/${productId}/tokens/${purchaseToken}`, {
                headers: { Authorization: `Bearer ${accessToken}` },
            });
            const data = response.data;
            if (data.purchaseState !== 0) {
                return res
                    .status(400)
                    .json({ message: "Invalid or unconfirmed purchase" });
            }
            const quantity = productId === "token_pack_1"
                ? 5
                : productId === "token_pack_2"
                    ? 15
                    : 30;
            yield this.tokenService.addPurchase(userId, xReferenceId, quantity);
            return this.responseManager.success("Token added successfully").send(res);
        }));
        this.getAvailableTokens = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const balance = yield this.tokenService.getAvailableTokens(userId);
            return this.responseManager.success("Success!", { balance });
        }));
    }
};
TokenController = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [errorManager_1.default,
        tokenService_1.TokenServices,
        responseManager_1.default])
], TokenController);
exports.default = TokenController;
