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
const responseManager_1 = __importDefault(require("../managers/responseManager"));
const placeService_1 = require("../services/placeService");
const errorManager_1 = __importDefault(require("../managers/errorManager"));
const exchangeRateService_1 = __importDefault(require("../services/exchangeRateService"));
let UtilsController = class UtilsController {
    constructor(asyncHandler, exchangeRateService, placeService, responseManager) {
        this.asyncHandler = asyncHandler;
        this.exchangeRateService = exchangeRateService;
        this.placeService = placeService;
        this.responseManager = responseManager;
        this.getLatestRates = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            const rates = yield this.exchangeRateService.getLatestRates();
            if (!rates)
                return this.responseManager
                    .error("No exchange rate available.")
                    .send(res, 400);
            return this.responseManager
                .success("Successful.", rates.quotes, {
                source: rates.source,
            })
                .send(res);
        }));
        this.getSpecificCountryRates = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            const { country } = req.query;
            const qoute = yield this.exchangeRateService.getSpecificCountryRates((country === null || country === void 0 ? void 0 : country.toString()) || "");
            if (!qoute)
                return this.responseManager
                    .error("No exchange qoute available.")
                    .send(res, 400);
            return this.responseManager.success("Successful.", qoute).send(res);
        }));
        this.getCities = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            const country = req.query.country;
            const cities = yield this.placeService.getCities(country);
            return this.responseManager
                .success("Successful.", cities.cities, cities.pagination)
                .send(res);
        }));
    }
};
UtilsController = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [errorManager_1.default,
        exchangeRateService_1.default,
        placeService_1.PlaceServices,
        responseManager_1.default])
], UtilsController);
exports.default = UtilsController;
