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
exports.PlaceServices = void 0;
const tsyringe_1 = require("tsyringe");
const services_1 = require("./services");
const places_1 = __importDefault(require("../models/places"));
let PlaceServices = class PlaceServices extends services_1.Services {
    constructor() {
        super(places_1.default);
        this.getCities = (country_1, search_1, ...args_1) => __awaiter(this, [country_1, search_1, ...args_1], void 0, function* (country, search, page = 1, limit = 20) {
            const query = {};
            if (country) {
                query.country = { $regex: `^${country}`, $options: "i" };
            }
            if (search) {
                query.city = { $regex: `^${search}`, $options: "i" };
            }
            const skip = (page - 1) * limit;
            const projection = { city: 1, lng: 1, lat: 1, _id: 0 };
            const [cities, total] = yield Promise.all([
                this.model.find(query, projection).skip(skip).limit(limit).lean(),
                this.model.countDocuments(query),
            ]);
            return {
                pagination: {
                    total,
                    page,
                    limit,
                    totalPages: Math.ceil(total / limit),
                },
                cities,
            };
        });
    }
};
exports.PlaceServices = PlaceServices;
exports.PlaceServices = PlaceServices = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [])
], PlaceServices);
