"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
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
exports.PropertyServices = void 0;
const tsyringe_1 = require("tsyringe");
const services_1 = require("../services");
const property_1 = require("../../models/propertyModels/property");
const property_2 = require("../../dtos/property");
const user_1 = require("../../models/user");
const mongoose_1 = __importStar(require("mongoose"));
const transactionManager_1 = __importDefault(require("../../managers/transactionManager"));
const propertyViewing_1 = require("../../models/propertyModels/propertyViewing");
const propertyReport_1 = require("../../models/propertyModels/propertyReport");
const tokenService_1 = require("../tokenService");
const token_1 = require("../../models/token");
const places_1 = __importDefault(require("../../models/places"));
const fuse_js_1 = __importDefault(require("fuse.js"));
let PropertyServices = class PropertyServices extends services_1.Services {
    constructor(transactionManager, tokenService) {
        super(property_1.Property);
        this.transactionManager = transactionManager;
        this.tokenService = tokenService;
        this.createProperty = (args, userId) => __awaiter(this, void 0, void 0, function* () {
            return this.transactionManager.withTransaction(() => __awaiter(this, void 0, void 0, function* () {
                yield this.validateInput(property_2.CreatePropertyDto, args);
                const session = this.transactionManager.session;
                const user = yield user_1.User.findById(userId).session(session);
                if (!user)
                    throw new Error("User not found");
                const updatedToken = yield token_1.Token.findOneAndUpdate({
                    userId: new mongoose_1.Types.ObjectId(userId),
                    balance: { $gt: 0 },
                }, [
                    {
                        $set: {
                            usedQuantity: { $add: ["$usedQuantity", 1] },
                            balance: {
                                $subtract: ["$totalPurchased", { $add: ["$usedQuantity", 1] }],
                            },
                        },
                    },
                ], { new: true, session });
                if (!updatedToken)
                    throw new Error("No available tokens left. Please purchase one to continue.");
                const [createdProperty] = yield this.model.create([args], { session });
                const propertyId = createdProperty._id;
                user.uploadedProperties.push(propertyId);
                yield user.save({ session });
                const { country, city } = createdProperty.location;
                const cityExists = yield places_1.default.exists({ country, city }).session(session);
                if (!cityExists) {
                    const basePlace = yield places_1.default.findOne({ country })
                        .lean()
                        .session(session);
                    const placeData = basePlace
                        ? Object.assign(Object.assign({}, basePlace), { _id: undefined, city, city_ascii: city, createdAt: new Date(), updatedAt: new Date() }) : { country, city };
                    yield places_1.default.create([placeData], { session });
                }
                return createdProperty;
            }));
        });
        this.uploadPropertyMedia = (_a) => __awaiter(this, [_a], void 0, function* ({ _id, files, }) {
            var _b, _c;
            const propertyId = this.validateObjectId(_id);
            const property = yield this.model.findById(propertyId);
            if (!property)
                throw new Error("Property not found");
            if (!(files === null || files === void 0 ? void 0 : files.length))
                return property;
            const imageUrls = [];
            const videoUrls = [];
            for (const f of files) {
                if (f.type === "images")
                    imageUrls.push(f.url);
                else if (f.type === "videos")
                    videoUrls.push(f.url);
            }
            (_b = property.images) !== null && _b !== void 0 ? _b : (property.images = []);
            (_c = property.videos) !== null && _c !== void 0 ? _c : (property.videos = []);
            const existingImages = new Set(property.images);
            const existingVideos = new Set(property.videos);
            const newImages = imageUrls.filter((url) => !existingImages.has(url));
            const newVideos = videoUrls.filter((url) => !existingVideos.has(url));
            if (newImages.length > 0)
                property.images.push(...newImages);
            if (newVideos.length > 0)
                property.videos.push(...newVideos);
            property.status = true;
            if (newImages.length > 0 || newVideos.length > 0) {
                yield property.save();
            }
            return property;
        });
        this.updateProperty = (_id, args) => __awaiter(this, void 0, void 0, function* () {
            this.validateObjectId(_id);
            const updatedProperty = yield this.model.findByIdAndUpdate(_id, args, {
                new: true,
                runValidators: true,
            });
            return updatedProperty;
        });
        this.updateLastActivatedAt = (_id, userId) => __awaiter(this, void 0, void 0, function* () {
            return this.transactionManager.withTransaction(() => __awaiter(this, void 0, void 0, function* () {
                const session = this.transactionManager.session;
                const validatedPropertyId = this.validateObjectId(_id);
                const validatedUserId = this.validateObjectId(userId);
                const updatedToken = yield token_1.Token.findOneAndUpdate({
                    userId: new mongoose_1.Types.ObjectId(validatedUserId),
                    balance: { $gt: 0 },
                }, [
                    {
                        $set: {
                            usedQuantity: { $add: ["$usedQuantity", 1] },
                            balance: {
                                $subtract: ["$totalPurchased", { $add: ["$usedQuantity", 1] }],
                            },
                        },
                    },
                ], { new: true, session });
                if (!updatedToken)
                    throw new Error("No available tokens left. Please purchase one to continue.");
                const eightWeeks = 8 * 7 * 24 * 60 * 60 * 1000;
                const expiresAt = new Date(Date.now() + eightWeeks);
                const args = {
                    lastActivatedAt: new Date(),
                    expiresAt,
                };
                const updatedProperty = yield this.model.findByIdAndUpdate(validatedPropertyId, args, {
                    new: true,
                    runValidators: true,
                    session,
                });
                return updatedProperty;
            }));
        });
        this.getProperty = (_id, userId, ip) => __awaiter(this, void 0, void 0, function* () {
            this.validateObjectId(_id);
            const propertyId = new mongoose_1.default.Types.ObjectId(_id);
            const property = yield property_1.Property.findOne({
                _id: propertyId,
            }).lean();
            if (!property)
                return null;
            return Object.assign({}, property);
        });
        this.getOwnersProperties = (_a) => __awaiter(this, [_a], void 0, function* ({ userId, page, limit, from, to, type, status, }) {
            this.validateObjectId(userId);
            const skip = (page - 1) * limit;
            // Build filter dynamically
            const filter = { userId };
            if (from || to) {
                filter.createdAt = {};
                if (from)
                    filter.createdAt.$gte = new Date(from);
                if (to)
                    filter.createdAt.$lte = new Date(to);
            }
            if (type)
                filter.type = type;
            if (status !== undefined)
                filter.status = status;
            const [properties, total] = yield Promise.all([
                this.model
                    .find(filter)
                    .select({
                    title: 1,
                    description: 1,
                    rentAmount: 1,
                    location: 1,
                    contact: 1,
                    images: { $slice: 1 },
                    status: 1,
                    type: 1,
                    createdAt: 1,
                })
                    .skip(skip)
                    .limit(limit)
                    .sort({ createdAt: -1 }),
                this.model.countDocuments(filter),
            ]);
            return {
                data: properties,
                pagination: {
                    page,
                    limit,
                    totalPages: Math.ceil(total / limit),
                    total,
                },
            };
        });
        this.searchPropertiesWithFilters = (query, ip) => __awaiter(this, void 0, void 0, function* () {
            const { page = 1, limit = 10, location, type, maxRent, search, country, toilet, bathroom, kitchen, waterAvailable, electricity, parking, userId, } = query;
            const filters = { status: true };
            if (search)
                filters.$text = { $search: search }; // requires text index
            if (type)
                filters.type = type;
            if (maxRent)
                filters.rentAmount = { $lte: maxRent };
            if (toilet)
                filters["amenities.toilet"] = toilet;
            if (bathroom)
                filters["amenities.bathroom"] = bathroom;
            if (kitchen)
                filters["amenities.kitchen"] = kitchen;
            if (waterAvailable !== undefined)
                filters["amenities.waterAvailable"] = waterAvailable;
            if (electricity !== undefined)
                filters["amenities.electricity"] = electricity;
            if (parking !== undefined)
                filters["amenities.parking"] = parking;
            if (country)
                filters["location.country"] = country;
            // Exclude reported properties
            let reportedIds = [];
            if (userId || ip) {
                const reports = yield propertyReport_1.PropertyReport.find(Object.assign(Object.assign({}, (userId ? { userId } : {})), (ip ? { ip } : {})), { propertyId: 1 }).lean();
                reportedIds = reports.map((r) => r.propertyId.toString());
                if (reportedIds.length > 0)
                    filters._id = { $nin: reportedIds };
            }
            // Fetch candidate properties (limit for Fuse.js)
            let properties = yield property_1.Property.find(filters)
                .sort({ createdAt: -1 })
                .limit(1000) // candidate pool for fuzzy search
                .lean();
            // Fuzzy city search
            if (location) {
                const fuse = new fuse_js_1.default(properties, {
                    keys: ["location.city"],
                    threshold: 0.3, // typo tolerance
                });
                const fuseResults = fuse.search(location);
                properties = fuseResults.map((r) => r.item);
                // Fallback: if city not found, use country-wide results
                if (properties.length === 0 && country) {
                    properties = yield property_1.Property.find(Object.assign({}, filters))
                        .sort({ createdAt: -1 })
                        .limit(1000)
                        .lean();
                }
            }
            // Track viewed properties
            const propertyIds = properties.map((p) => p._id.toString());
            let viewedSet = new Set();
            if (propertyIds.length > 0) {
                let views;
                if (userId) {
                    views = yield propertyViewing_1.PropertyViewing.find({ propertyId: { $in: propertyIds }, userId }, { propertyId: 1 }).lean();
                }
                else if (ip) {
                    views = yield propertyViewing_1.PropertyViewing.find({ propertyId: { $in: propertyIds }, ip }, { propertyId: 1 }).lean();
                }
                if (views)
                    viewedSet = new Set(views.map((v) => v.propertyId.toString()));
            }
            // Add hasViewed flag
            const updatedProperties = properties.map((prop) => (Object.assign(Object.assign({}, prop), { hasViewed: viewedSet.has(prop._id.toString()) })));
            // Pagination
            const total = updatedProperties.length;
            const paginated = updatedProperties.slice((page - 1) * limit, page * limit);
            return {
                data: paginated,
                pagination: {
                    page,
                    limit,
                    totalPages: Math.ceil(total / limit),
                    total,
                },
            };
        });
        this.getNearByProperties = (lat, lon, userId, ip) => __awaiter(this, void 0, void 0, function* () {
            const filters = {
                status: true,
                $and: [
                    { videos: { $ne: null } },
                    { videos: { $not: { $size: 0 } } },
                    { images: { $ne: null } },
                    { images: { $not: { $size: 0 } } },
                ],
            };
            if (lat !== undefined && lon !== undefined) {
                filters.location = {
                    $geoWithin: {
                        $centerSphere: [
                            [lon, lat], // [lng, lat]
                            100 / 6378.1, // radius in radians (50 km / Earth's radius in km)
                        ],
                    },
                };
            }
            if (userId)
                filters.userId = { $ne: userId };
            if (userId || ip) {
                const reports = yield propertyReport_1.PropertyReport.find(Object.assign(Object.assign({}, (userId ? { userId } : {})), (ip ? { ip } : {})), { propertyId: 1 }).lean();
                const reportedIds = reports.map((r) => r.propertyId.toString());
                if (reportedIds.length > 0) {
                    filters._id = { $nin: reportedIds };
                }
            }
            const properties = yield property_1.Property.find(filters, {
                _id: 1,
                type: 1,
                size: 1,
                title: 1,
                description: 1,
                currency: 1,
                paymentFrequency: 1,
                rentAmount: 1,
                videos: 1,
                images: 1,
                thumbnailUrl: 1,
                userId: 1,
                createdAt: 1,
                averageRating: 1,
            })
                .sort({ createdAt: -1 })
                .limit(15)
                .lean();
            const updatedProperties = properties.map((p) => (Object.assign(Object.assign({}, p), { thumbnailUrl: p.images && p.images.length > 0 ? p.images[0] : null })));
            return updatedProperties;
        });
        this.getUniqueCities = (country) => __awaiter(this, void 0, void 0, function* () {
            let pipeline = [];
            if (country) {
                pipeline.push({
                    $match: { "location.country": country },
                });
            }
            pipeline.push({
                $group: { _id: "$location.city" },
            });
            const cities = yield this.model.aggregate(pipeline);
            return cities.map((city) => city._id);
        });
        this.getFavouriteProperties = (_ids, userId, ip) => __awaiter(this, void 0, void 0, function* () {
            if (!_ids || !Array.isArray(_ids) || _ids.length === 0) {
                return [];
            }
            let reportedIds = [];
            if (userId || ip) {
                const reports = yield propertyReport_1.PropertyReport.find(Object.assign(Object.assign({}, (userId ? { userId } : {})), (ip ? { ip } : {})), { propertyId: 1 }).lean();
                reportedIds = reports.map((r) => r.propertyId.toString());
            }
            const matchConditions = {
                _id: { $in: _ids.map((id) => new mongoose_1.default.Types.ObjectId(id)) },
            };
            if (reportedIds.length > 0) {
                matchConditions._id.$nin = reportedIds.map((id) => new mongoose_1.default.Types.ObjectId(id));
            }
            const properties = yield this.model.aggregate([
                { $match: matchConditions },
                {
                    $project: {
                        _id: 1,
                        image: { $arrayElemAt: ["$images", 0] },
                        title: 1,
                        city: "$location.city",
                    },
                },
            ]);
            return properties;
        });
        this.changeStatusCronOperation = () => __awaiter(this, void 0, void 0, function* () {
            yield this.model.updateMany({ expiresAt: { $lte: new Date() } }, { $set: { status: false } });
        });
    }
    searchPropertiesWithGeospatial(_a) {
        return __awaiter(this, arguments, void 0, function* ({ lng, lat, maxDistanceInMeters = 5000, searchQuery, propertyType, ip, userId, }) {
            if (typeof lng !== "number" ||
                typeof lat !== "number" ||
                isNaN(lng) ||
                isNaN(lat)) {
                throw new Error("Invalid longitude or latitude");
            }
            let reportedIds = [];
            // Only fetch reported properties if userId or ip exists
            if (userId || ip) {
                const reports = yield propertyReport_1.PropertyReport.find(Object.assign(Object.assign({}, (userId ? { userId } : {})), (ip ? { ip } : {})), { propertyId: 1 }).lean();
                reportedIds = reports.map((r) => r.propertyId.toString());
            }
            const pipeline = [
                {
                    $geoNear: {
                        near: { type: "Point", coordinates: [lng, lat] },
                        distanceField: "dist.calculated",
                        maxDistance: maxDistanceInMeters,
                        spherical: true,
                    },
                },
            ];
            const matchConditions = [];
            // Exclude reported properties only if we have any
            if (reportedIds.length > 0) {
                matchConditions.push({
                    _id: { $nin: reportedIds.map((id) => new mongoose_1.default.Types.ObjectId(id)) },
                });
            }
            // Add search query conditions if provided
            if (searchQuery && searchQuery.trim() !== "") {
                matchConditions.push({
                    $or: [
                        { title: { $regex: searchQuery, $options: "i" } },
                        { description: { $regex: searchQuery, $options: "i" } },
                    ],
                });
            }
            // Add property type condition if provided
            if (propertyType && propertyType.trim() !== "") {
                matchConditions.push({
                    type: { $regex: `^${propertyType}$`, $options: "i" },
                });
            }
            // Push $match only if we have at least one condition
            if (matchConditions.length > 0) {
                pipeline.push({
                    $match: matchConditions.length === 1
                        ? matchConditions[0]
                        : { $and: matchConditions },
                });
            }
            // Project fields
            pipeline.push({
                $project: {
                    _id: 1,
                    title: 1,
                    type: 1,
                    description: 1,
                    location: {
                        coordinates: 1,
                        street: "$location.street",
                        landmark: "$location.landmark",
                    },
                },
            });
            const results = yield this.model.aggregate(pipeline);
            return results;
        });
    }
};
exports.PropertyServices = PropertyServices;
exports.PropertyServices = PropertyServices = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [transactionManager_1.default,
        tokenService_1.TokenServices])
], PropertyServices);
