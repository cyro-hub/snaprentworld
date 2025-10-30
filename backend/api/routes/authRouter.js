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
const express_1 = require("express");
const tsyringe_1 = require("tsyringe");
const authController_1 = __importDefault(require("../controllers/authController"));
let AuthRouter = class AuthRouter {
    constructor(authController) {
        this.authController = authController;
        this.authRouter = (0, express_1.Router)();
        this.initRoutes();
    }
    initRoutes() {
        this.authRouter.route("/").post(this.authController.login);
        this.authRouter.route("/register").post(this.authController.register);
        this.authRouter.route("/google").post(this.authController.loginWithGoogle);
        this.authRouter
            .route("/change-password")
            .put(this.authController.authenticate, this.authController.changePassword);
        this.authRouter.route("/refresh").post(this.authController.refreshToken);
        this.authRouter
            .route("/verify-token")
            .post(this.authController.authenticate, this.authController.verifyToken);
    }
};
AuthRouter = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [authController_1.default])
], AuthRouter);
exports.default = AuthRouter;
