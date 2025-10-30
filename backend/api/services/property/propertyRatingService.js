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
exports.PropertyRatingServices = void 0;
const tsyringe_1 = require("tsyringe");
const services_1 = require("../services");
const propertyRating_1 = require("../../models/propertyModels/propertyRating");
const property_1 = require("../../models/propertyModels/property");
let PropertyRatingServices = class PropertyRatingServices extends services_1.Services {
    constructor() {
        super(propertyRating_1.PropertyRating);
        this.addPropertyRating = (_a, _id_1, userId_1) => __awaiter(this, [_a, _id_1, userId_1], void 0, function* ({ stars, comment }, _id, userId) {
            const propertyId = this.validateObjectId(_id);
            const property = yield property_1.Property.findById(propertyId, {
                _id: 1,
                commentCount: 1,
            });
            if (!property) {
                throw new Error("Property not found");
            }
            const userObjectId = this.validateObjectId(userId);
            const rating = yield propertyRating_1.PropertyRating.findOneAndUpdate({ propertyId, userId: userObjectId }, {
                $set: {
                    stars,
                    comment,
                    createdAt: new Date(),
                },
            }, { upsert: true, new: true });
            const stats = yield propertyRating_1.PropertyRating.aggregate([
                { $match: { propertyId } },
                { $group: { _id: "$propertyId", avgStars: { $avg: "$stars" } } },
            ]);
            let avgRating = stats.length > 0 ? stats[0].avgStars : 0;
            avgRating = Math.round(avgRating * 2) / 2;
            yield property_1.Property.updateOne({ _id: propertyId }, {
                $set: { averageRating: avgRating },
            });
            return rating;
        });
        this.getReviewsAndRating = (_id_1, ...args_1) => __awaiter(this, [_id_1, ...args_1], void 0, function* (_id, page = 1, limit = 3) {
            var _a, _b, _c, _d, _e;
            const propertyId = this.validateObjectId(_id);
            const skip = (page - 1) * limit;
            const pipeline = [
                { $match: { propertyId } },
                {
                    $lookup: {
                        from: "users",
                        localField: "userId",
                        foreignField: "_id",
                        as: "user",
                    },
                },
                {
                    $unwind: { path: "$user", preserveNullAndEmptyArrays: true },
                },
                {
                    $addFields: {
                        user: {
                            fullName: { $ifNull: ["$user.fullName", "Anonymous"] },
                            image: { $ifNull: ["$user.image", null] },
                        },
                    },
                },
                { $sort: { createdAt: -1 } },
                {
                    $facet: {
                        reviews: [{ $skip: skip }, { $limit: limit }],
                        totalCount: [{ $count: "count" }],
                    },
                },
            ];
            const result = yield propertyRating_1.PropertyRating.aggregate(pipeline);
            const reviews = ((_a = result[0]) === null || _a === void 0 ? void 0 : _a.reviews) || [];
            const totalReviews = ((_c = (_b = result[0]) === null || _b === void 0 ? void 0 : _b.totalCount[0]) === null || _c === void 0 ? void 0 : _c.count) || 0;
            const property = yield property_1.Property.findById(propertyId, {
                averageRating: 1,
                viewCount: 1,
            }).lean();
            if (!property)
                throw new Error("Property not found");
            const formattedReviews = reviews.map((review) => ({
                _id: review._id,
                stars: review.stars,
                comment: review.comment,
                createdAt: review.createdAt,
                user: {
                    fullName: this.maskName(review.user.fullName),
                    image: review.user.image,
                },
            }));
            return {
                pagination: {
                    averageRating: (_d = property.averageRating) !== null && _d !== void 0 ? _d : 0,
                    viewCount: (_e = property.viewCount) !== null && _e !== void 0 ? _e : 0,
                    totalReviews,
                    page,
                    limit,
                    totalPages: Math.ceil(totalReviews / limit),
                },
                reviews: formattedReviews,
            };
        });
    }
};
exports.PropertyRatingServices = PropertyRatingServices;
exports.PropertyRatingServices = PropertyRatingServices = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [])
], PropertyRatingServices);
