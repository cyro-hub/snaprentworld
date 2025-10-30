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
exports.PropertyReportServices = void 0;
const tsyringe_1 = require("tsyringe");
const services_1 = require("../services");
const property_1 = require("../../models/propertyModels/property");
const propertyReport_1 = require("../../models/propertyModels/propertyReport");
let PropertyReportServices = class PropertyReportServices extends services_1.Services {
    constructor() {
        super(propertyReport_1.PropertyReport);
        this.addPropertyReport = (reason, _id, userId, ip) => __awaiter(this, void 0, void 0, function* () {
            const propertyId = this.validateObjectId(_id);
            const property = yield property_1.Property.findById(propertyId, { _id: 1 });
            if (!property) {
                throw new Error("Property not found");
            }
            const filter = { propertyId };
            if (userId) {
                filter.userId = this.validateObjectId(userId);
            }
            else if (ip) {
                filter.ip = ip;
            }
            else {
                throw new Error("Either userId or IP must be provided");
            }
            const report = yield this.model.findOneAndUpdate(filter, {
                $set: {
                    reason,
                    ip,
                    userId: userId ? this.validateObjectId(userId) : undefined,
                    createdAt: new Date(),
                },
            }, { upsert: true, new: true });
            const totalReports = yield this.model.countDocuments({ propertyId });
            yield property_1.Property.updateOne({ _id: propertyId }, { $set: { reportCount: totalReports } });
            return report;
        });
    }
};
exports.PropertyReportServices = PropertyReportServices;
exports.PropertyReportServices = PropertyReportServices = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [])
], PropertyReportServices);
