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
const utiliseController_1 = __importDefault(require("../controllers/utiliseController"));
let UtilsRouter = class UtilsRouter {
    constructor(utilsController) {
        this.utilsController = utilsController;
        this.exchangeRateRouter = (0, express_1.Router)();
        this.initRoutes();
    }
    initRoutes() {
        this.exchangeRateRouter.get("/current/exchange-rate", this.utilsController.getLatestRates);
        this.exchangeRateRouter.get("/current/exchange-rate/specific", this.utilsController.getSpecificCountryRates);
        this.exchangeRateRouter.get("/places", this.utilsController.getCities);
    }
};
UtilsRouter = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [utiliseController_1.default])
], UtilsRouter);
exports.default = UtilsRouter;
