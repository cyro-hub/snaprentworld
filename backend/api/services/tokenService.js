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
Object.defineProperty(exports, "__esModule", { value: true });
exports.TokenServices = void 0;
const tsyringe_1 = require("tsyringe");
const services_1 = require("./services");
const token_1 = require("../models/token");
let TokenServices = class TokenServices extends services_1.Services {
    constructor() {
        super(token_1.Token);
    }
    addPurchase(userId, xReferenceId, quantity, session) {
        return __awaiter(this, void 0, void 0, function* () {
            const existing = yield this.model
                .findOne({ userId })
                .session(session || null);
            if (existing) {
                const alreadyExists = existing.purchases.some((p) => p.xReferenceId === xReferenceId);
                if (alreadyExists)
                    return;
                existing.totalPurchased += quantity;
                existing.balance = existing.totalPurchased - existing.usedQuantity;
                existing.purchases.push({
                    xReferenceId,
                    quantity,
                    status: "paid",
                });
                yield existing.save({ session });
            }
            else {
                yield this.model.create([
                    {
                        userId,
                        totalPurchased: quantity,
                        usedQuantity: 0,
                        balance: quantity,
                        purchases: [{ xReferenceId, quantity, status: "paid" }],
                    },
                ], { session });
            }
        });
    }
    getAvailableTokens(userId) {
        return __awaiter(this, void 0, void 0, function* () {
            var _a;
            const validatedUserId = this.validateObjectId(userId);
            const userTokens = yield this.model
                .findOne({ validatedUserId })
                .select("balance")
                .lean();
            return (_a = userTokens === null || userTokens === void 0 ? void 0 : userTokens.balance) !== null && _a !== void 0 ? _a : 0;
        });
    }
};
exports.TokenServices = TokenServices;
exports.TokenServices = TokenServices = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [])
], TokenServices);
