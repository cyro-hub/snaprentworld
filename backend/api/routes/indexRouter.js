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
const express_1 = require("express");
const propertyRouter_1 = __importDefault(require("./propertyRouter"));
const authRouter_1 = __importDefault(require("./authRouter"));
const rateLimitingManager_1 = __importDefault(require("../managers/rateLimitingManager"));
const userRouter_1 = __importDefault(require("./userRouter"));
const authController_1 = __importDefault(require("../controllers/authController"));
const utilityRouter_1 = __importDefault(require("./utilityRouter"));
const propertyReelsRouter_1 = __importDefault(require("./propertyReelsRouter"));
const tokenRouter_1 = __importDefault(require("./tokenRouter"));
let AppRouter = class AppRouter {
    constructor(propertyRouter, reelsRouter, authRouter, tokenRouter, rateLimiter, userRouter, authController, exchangeRateRouter) {
        this.propertyRouter = propertyRouter;
        this.reelsRouter = reelsRouter;
        this.authRouter = authRouter;
        this.tokenRouter = tokenRouter;
        this.rateLimiter = rateLimiter;
        this.userRouter = userRouter;
        this.authController = authController;
        this.exchangeRateRouter = exchangeRateRouter;
        this.appRouter = (0, express_1.Router)();
        this.initializeRoutes();
    }
    initializeRoutes() {
        this.appRouter.use("/properties", this.rateLimiter.searchLimiter, this.propertyRouter.propertyRouter);
        this.appRouter.use("/reels", this.reelsRouter.reelsRouter);
        this.appRouter.use("/auth", this.rateLimiter.loginLimiter, this.authRouter.authRouter);
        this.appRouter.use("/users", this.rateLimiter.loginLimiter, this.authController.authenticate, this.userRouter.userRouter);
        this.appRouter.use("/utils", this.rateLimiter.searchLimiter, this.exchangeRateRouter.exchangeRateRouter);
        this.appRouter.use("/token", this.rateLimiter.loginLimiter, this.tokenRouter.tokenRouter);
    }
};
AppRouter = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [propertyRouter_1.default,
        propertyReelsRouter_1.default,
        authRouter_1.default,
        tokenRouter_1.default,
        rateLimitingManager_1.default,
        userRouter_1.default,
        authController_1.default,
        utilityRouter_1.default])
], AppRouter);
exports.default = AppRouter;
