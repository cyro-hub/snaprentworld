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
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const tsyringe_1 = require("tsyringe");
const express_rate_limit_1 = __importDefault(require("express-rate-limit"));
const responseManager_1 = __importDefault(require("./responseManager"));
let RateLimiterManager = class RateLimiterManager {
    constructor(responseManager) {
        this.responseManager = responseManager;
        this.loginLimiter = (0, express_rate_limit_1.default)({
            windowMs: 60 * 1000,
            max: 10,
            standardHeaders: true,
            legacyHeaders: false,
            handler: (req, res) => {
                return this.responseManager
                    .error("Too many attempts, please try again later.")
                    .send(res, 429);
            },
        });
        this.searchLimiter = (0, express_rate_limit_1.default)({
            windowMs: 60 * 1000,
            max: 200,
            standardHeaders: true,
            legacyHeaders: false,
            handler: (req, res) => {
                return this.responseManager
                    .error("Too many searches, please slow down.")
                    .send(res, 429);
            },
        });
        this.heavyTaskLimiter = (0, express_rate_limit_1.default)({
            windowMs: 60 * 1000,
            max: 20,
            standardHeaders: true,
            legacyHeaders: false,
            handler: (req, res) => {
                return this.responseManager
                    .error("Too many requests for this resource, please wait a minute.")
                    .send(res, 429);
            },
        });
    }
};
RateLimiterManager = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [responseManager_1.default])
], RateLimiterManager);
exports.default = RateLimiterManager;
