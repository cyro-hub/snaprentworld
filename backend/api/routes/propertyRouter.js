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
const propertyController_1 = __importDefault(require("../controllers/propertyController"));
const authController_1 = __importDefault(require("../controllers/authController"));
const rateLimitingManager_1 = __importDefault(require("../managers/rateLimitingManager"));
let PropertyRouter = class PropertyRouter {
    constructor(propertyController, authController, rateLimiter) {
        this.propertyController = propertyController;
        this.authController = authController;
        this.rateLimiter = rateLimiter;
        this.propertyRouter = (0, express_1.Router)();
        this.initRoutes();
    }
    initRoutes() {
        this.propertyRouter
            .route("/")
            .post(this.rateLimiter.loginLimiter, this.authController.authenticate, this.propertyController.createProperty);
        this.propertyRouter
            .route("/:_id")
            .put(this.rateLimiter.loginLimiter, this.authController.authenticate, this.propertyController.updateProperty);
        this.propertyRouter
            .route("/activate/:_id")
            .put(this.rateLimiter.loginLimiter, this.authController.authenticate, this.propertyController.updateProperty);
        this.propertyRouter
            .route("/")
            .get(this.authController.getUserId, this.propertyController.getProperty);
        this.propertyRouter
            .route("/owner")
            .get(this.authController.authenticate, this.propertyController.getOwnersProperties);
        this.propertyRouter
            .route("/nearby")
            .get(this.authController.getUserId, this.propertyController.getNearByProperties);
        this.propertyRouter
            .route("/search")
            .get(this.authController.getUserId, this.propertyController.searchPropertiesWithFilters);
        this.propertyRouter
            .route("/explore")
            .get(this.authController.getUserId, this.propertyController.searchPropertiesWithGeospatial);
        this.propertyRouter
            .route("/cities")
            .get(this.propertyController.getUniqueCities);
        this.propertyRouter
            .route("/favourite")
            .post(this.authController.getUserId, this.propertyController.getFavouriteProperties);
        this.propertyRouter
            .route("/property-files")
            .post(this.authController.authenticate, this.propertyController.uploadPropertyMedia);
        //reports on properties
        this.propertyRouter
            .route("/:_id/report")
            .post(this.propertyController.addPropertyReport);
        //ratings and reviews of properties
        this.propertyRouter
            .route("/:_id/rate")
            .post(this.authController.authenticate, this.propertyController.addPropertyRating);
        this.propertyRouter
            .route("/:_id/rate")
            .get(this.propertyController.getReviewsAndRating);
        //views of properties
        this.propertyRouter
            .route("/:_id/view")
            .post(this.authController.getUserId, this.propertyController.addPropertyViews);
    }
};
PropertyRouter = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [propertyController_1.default,
        authController_1.default,
        rateLimitingManager_1.default])
], PropertyRouter);
exports.default = PropertyRouter;
