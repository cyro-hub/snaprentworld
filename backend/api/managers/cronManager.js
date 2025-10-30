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
const node_cron_1 = __importDefault(require("node-cron"));
const propertyService_1 = require("../services/property/propertyService");
const exchangeRateService_1 = __importDefault(require("../services/exchangeRateService"));
let CronManager = class CronManager {
    constructor(exchangeRate, propertyService) {
        this.exchangeRate = exchangeRate;
        this.propertyService = propertyService;
        this.init();
    }
    init() {
        node_cron_1.default.schedule("0 0 * * *", () => __awaiter(this, void 0, void 0, function* () {
            yield this.propertyService.changeStatusCronOperation();
        }));
        //schedule to run every 2days in the noon
        node_cron_1.default.schedule("0 12 */2 * *", () => __awaiter(this, void 0, void 0, function* () {
            yield this.exchangeRate.updateRates();
        }));
        // Example: run every hour
        node_cron_1.default.schedule("0 * * * *", () => __awaiter(this, void 0, void 0, function* () {
            // console.log("Running hourly cron job...");
        }));
    }
};
CronManager = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [exchangeRateService_1.default,
        propertyService_1.PropertyServices])
], CronManager);
exports.default = CronManager;
