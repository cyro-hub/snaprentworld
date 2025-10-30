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
Object.defineProperty(exports, "__esModule", { value: true });
exports.PropertyViewingServices = void 0;
const tsyringe_1 = require("tsyringe");
const services_1 = require("../services");
const propertyViewing_1 = require("../../models/propertyModels/propertyViewing");
const mongoose_1 = require("mongoose");
const property_1 = require("../../models/propertyModels/property");
let PropertyViewingServices = class PropertyViewingServices extends services_1.Services {
    constructor() {
        super(propertyViewing_1.PropertyViewing);
        this.addPropertyViews = (_id, userId, ip) => __awaiter(this, void 0, void 0, function* () {
            const propertyId = this.validateObjectId(_id);
            const property = yield property_1.Property.findById(propertyId, { _id: 1 });
            if (!property) {
                throw new Error("Property not found");
            }
            const query = { propertyId };
            if (userId) {
                query.userId = new mongoose_1.Types.ObjectId(userId);
            }
            else if (ip) {
                query.ip = ip;
            }
            const viewing = yield this.model.findOneAndUpdate(query, { $set: { viewedAt: new Date() } }, { upsert: true, new: false });
            if (!viewing) {
                yield property_1.Property.updateOne({ _id: propertyId }, { $inc: { viewCount: 1 } });
            }
            return { success: true };
        });
    }
};
exports.PropertyViewingServices = PropertyViewingServices;
exports.PropertyViewingServices = PropertyViewingServices = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [])
], PropertyViewingServices);
