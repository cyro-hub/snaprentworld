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
const rateLimitingManager_1 = __importDefault(require("../managers/rateLimitingManager"));
const reelsController_1 = __importDefault(require("../controllers/reelsController"));
let ReelsRouter = class ReelsRouter {
    constructor(reelsController, authController, rateLimiter) {
        this.reelsController = reelsController;
        this.authController = authController;
        this.rateLimiter = rateLimiter;
        this.reelsRouter = (0, express_1.Router)();
        this.initRoutes();
    }
    initRoutes() {
        this.reelsRouter
            .route("/comments/:_commentId/reactions")
            .post(this.rateLimiter.loginLimiter, this.authController.authenticate, this.reelsController.addCommentReaction);
        this.reelsRouter
            .route("/properties/:_propertyId/reactions")
            .post(this.rateLimiter.loginLimiter, this.authController.authenticate, this.reelsController.addReactionToProperty);
        this.reelsRouter
            .route("/:_id/comments")
            .post(this.rateLimiter.loginLimiter, this.authController.authenticate, this.reelsController.addComment);
        this.reelsRouter
            .route("/:_id/comments")
            .get(this.rateLimiter.searchLimiter, this.authController.getUserId, this.reelsController.getComments);
        this.reelsRouter
            .route("/search")
            .get(this.rateLimiter.searchLimiter, this.authController.getUserId, this.reelsController.getReels);
    }
};
ReelsRouter = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [reelsController_1.default,
        authController_1.default,
        rateLimitingManager_1.default])
], ReelsRouter);
exports.default = ReelsRouter;
