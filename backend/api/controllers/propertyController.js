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
const propertyService_1 = require("../services/property/propertyService");
const responseManager_1 = __importDefault(require("../managers/responseManager"));
const utilityService_1 = require("../services/utilityService");
const propertyViewingService_1 = require("../services/property/propertyViewingService");
const propertyRatingService_1 = require("../services/property/propertyRatingService");
const propertyReportingService_1 = require("../services/property/propertyReportingService");
const errorManager_1 = __importDefault(require("../managers/errorManager"));
let PropertyController = class PropertyController {
    constructor(asyncHandler, propertyService, propertyViewingService, propertyRatingService, propertyReportServices, responseManager) {
        this.asyncHandler = asyncHandler;
        this.propertyService = propertyService;
        this.propertyViewingService = propertyViewingService;
        this.propertyRatingService = propertyRatingService;
        this.propertyReportServices = propertyReportServices;
        this.responseManager = responseManager;
        this.createProperty = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const newProperty = Object.assign(Object.assign({}, req.body), { userId });
            const property = yield this.propertyService.createProperty(newProperty, userId);
            return this.responseManager
                .success("Property created successfully", property)
                .send(res);
        }));
        this.updateProperty = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            const property = yield this.propertyService.updateProperty(req.params._id, req.body);
            return this.responseManager
                .success("Property updated successfully", property)
                .send(res);
        }));
        this.updateLastActivatedAt = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const property = yield this.propertyService.updateLastActivatedAt(req.params._id, userId);
            return this.responseManager
                .success("Property updated successfully", property)
                .send(res);
        }));
        this.getProperty = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            const property = yield this.propertyService.getProperty(req.query._id);
            return this.responseManager
                .success("Property fetched successfully", property)
                .send(res, 200);
        }));
        this.getOwnersProperties = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const { type, status, to, from, limit, page } = req.query;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            // Parse boolean status
            const parsedStatus = status ? (0, utilityService_1.parseBoolean)(status) : undefined;
            // Parse from/to dates
            const parsedFrom = from ? from : undefined;
            const parsedTo = to ? to : undefined;
            // Build query object
            const query = {
                userId,
                page: Number(page) || 1,
                limit: Number(limit) || 10,
            };
            if (parsedStatus !== null)
                query.status = parsedStatus;
            if (type)
                query.type = type;
            if (parsedFrom)
                query.from = parsedFrom;
            if (parsedTo)
                query.to = parsedTo;
            const properties = yield this.propertyService.getOwnersProperties(query);
            return this.responseManager
                .success("Properties fetched successfully", properties === null || properties === void 0 ? void 0 : properties.data, properties === null || properties === void 0 ? void 0 : properties.pagination)
                .send(res);
        }));
        this.getNearByProperties = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const lon = parseFloat(req.query.lon);
            const lat = parseFloat(req.query.lat);
            const ip = req === null || req === void 0 ? void 0 : req.ip;
            if (isNaN(lat) || isNaN(lon)) {
                return this.responseManager
                    .error("Valid latitude and longitude are required")
                    .send(res, 400);
            }
            const properties = yield this.propertyService.getNearByProperties(lat, lon, userId, ip);
            return this.responseManager
                .success("Property fetched successfully", properties)
                .send(res, 200);
        }));
        this.searchPropertiesWithFilters = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const limit = Number(req.query.limit);
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const ip = req === null || req === void 0 ? void 0 : req.ip;
            const query = Object.assign(Object.assign({}, req.query), { limit: limit || 10, userId });
            const results = yield this.propertyService.searchPropertiesWithFilters(query, ip);
            return this.responseManager
                .success("Properties fetched successfully", results === null || results === void 0 ? void 0 : results.data, results === null || results === void 0 ? void 0 : results.pagination)
                .send(res);
        }));
        this.searchPropertiesWithGeospatial = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const { lon, lat, search, propertyType } = req.query;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const ip = req === null || req === void 0 ? void 0 : req.ip;
            const longitude = lon ? parseFloat(lon) : undefined;
            const latitude = lat ? parseFloat(lat) : undefined;
            if (!longitude || !latitude || isNaN(longitude) || isNaN(latitude)) {
                return this.responseManager
                    .error("Longitude and latitude are required and must be numbers")
                    .send(res, 400);
            }
            const results = yield this.propertyService.searchPropertiesWithGeospatial({
                lng: longitude,
                lat: latitude,
                searchQuery: search,
                propertyType: propertyType,
                userId,
                ip,
            });
            return this.responseManager
                .success("Properties fetched successfully", results)
                .send(res);
        }));
        this.getUniqueCities = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            const towns = yield this.propertyService.getUniqueCities(req.query.country || null);
            return this.responseManager
                .success("Towns fetched successfully", towns)
                .send(res, 200);
        }));
        this.getFavouriteProperties = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const ip = req === null || req === void 0 ? void 0 : req.ip;
            const favProperties = yield this.propertyService.getFavouriteProperties(req.body.favIds, userId, ip);
            return this.responseManager
                .success("favProperties fetched successfully", favProperties)
                .send(res, 200);
        }));
        this.addPropertyReport = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const { _id } = req.params;
            const { reason } = req.body;
            if (!reason) {
                return this.responseManager.error("Reason is required").send(res, 400);
            }
            yield this.propertyReportServices.addPropertyReport(reason, _id, userId, req === null || req === void 0 ? void 0 : req.ip);
            return this.responseManager
                .success("Your report has been submitted.")
                .send(res);
        }));
        this.addPropertyRating = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const { _id } = req.params;
            const { stars, comment } = req.body;
            if (!stars || !comment) {
                return this.responseManager.error("Comment is required").send(res, 400);
            }
            const review = yield this.propertyRatingService.addPropertyRating({ stars, comment }, _id, userId);
            return this.responseManager
                .success("Your review has been submitted.", review)
                .send(res);
        }));
        this.addPropertyViews = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const { _id } = req.params;
            yield this.propertyViewingService.addPropertyViews(_id, userId, req.ip);
            return this.responseManager.success("").send(res);
        }));
        this.getReviewsAndRating = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            const { _id } = req.params;
            const limit = req.query.limit ? Number(req.query.limit) : undefined;
            const page = req.query.page ? Number(req.query.page) : undefined;
            const result = yield this.propertyRatingService.getReviewsAndRating(_id, page, limit);
            return this.responseManager
                .success("Successful.", result.reviews, result.pagination)
                .send(res);
        }));
        this.uploadPropertyMedia = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            const { propertyId, files } = req.body;
            const updatedProperty = yield this.propertyService.uploadPropertyMedia({
                _id: propertyId,
                files,
            });
            return this.responseManager
                .success("Successful.", updatedProperty)
                .send(res);
        }));
    }
};
PropertyController = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [errorManager_1.default,
        propertyService_1.PropertyServices,
        propertyViewingService_1.PropertyViewingServices,
        propertyRatingService_1.PropertyRatingServices,
        propertyReportingService_1.PropertyReportServices,
        responseManager_1.default])
], PropertyController);
exports.default = PropertyController;
