"use strict";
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
const axios_1 = __importDefault(require("axios"));
const services_1 = require("./services");
const exchangeRate_1 = __importDefault(require("../models/exchangeRate"));
const countriesData_1 = require("../constants/countriesData");
class ExchangeRateService extends services_1.Services {
    constructor() {
        super(exchangeRate_1.default);
        this.API_URL = process.env.EXCHANGE_API_URL || "https://api.exchangerate.host/live";
        this.ACCESS_KEY = process.env.EXCHANGE_ACCESS_KEY;
    }
    getLatestRates() {
        return __awaiter(this, void 0, void 0, function* () {
            return yield this.model
                .findOne()
                .sort({ createdAt: -1 })
                .lean()
                .exec();
        });
    }
    getSpecificCountryRates(country) {
        return __awaiter(this, void 0, void 0, function* () {
            var _a, _b;
            const result = yield this.model.findOne({ "quotes.country": { $regex: new RegExp(`^${country}$`, "i") } }, { "quotes.$": 1, _id: 0 }, { sort: { timestamp: -1 } });
            return (_b = (_a = result === null || result === void 0 ? void 0 : result.quotes) === null || _a === void 0 ? void 0 : _a[0]) !== null && _b !== void 0 ? _b : null;
        });
    }
    updateRates() {
        return __awaiter(this, void 0, void 0, function* () {
            const data = yield this._fetchRatesFromApi();
            if (data.success) {
                return yield this.model.create(data);
            }
            return;
        });
    }
    _fetchRatesFromApi() {
        return __awaiter(this, void 0, void 0, function* () {
            const response = yield axios_1.default.get(this.API_URL, {
                params: {
                    access_key: this.ACCESS_KEY,
                    source: "EUR",
                },
            });
            const data = response.data;
            const quotesArray = Object.entries(data.quotes).map(([currency, rate]) => {
                const currencyCode = currency.substring(3);
                const country = countriesData_1.countriesData.find((country) => country.currency === currencyCode);
                return {
                    currency: currencyCode,
                    country: country ? country.name : null,
                    countryCode: country ? country.code : null,
                    rate: data.quotes[currency],
                    symbol: country ? country.symbol : null,
                };
            });
            return Object.assign(Object.assign({}, data), { quotes: quotesArray });
        });
    }
}
exports.default = ExchangeRateService;
