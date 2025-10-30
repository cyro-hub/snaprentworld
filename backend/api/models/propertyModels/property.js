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
Object.defineProperty(exports, "__esModule", { value: true });
exports.Property = void 0;
const mongoose_1 = __importStar(require("mongoose"));
const GeoJSONPointSchema = new mongoose_1.Schema({
    type: { type: String, enum: ["Point"], required: true, default: "Point" },
    coordinates: {
        type: [Number],
        required: true,
        validate: {
            validator: (arr) => arr.length === 2,
            message: "Coordinates must be [lng, lat]",
        },
    },
    country: { type: String },
    city: { type: String },
    block: { type: String },
    street: { type: String },
    landmark: { type: String },
}, { _id: false });
const AmenitiesSchema = new mongoose_1.Schema({
    toilet: { type: String, enum: ["private", "shared"] },
    bathroom: { type: String, enum: ["private", "shared"] },
    kitchen: { type: String, enum: ["private", "shared"] },
    meterType: { type: String, enum: ["prepaid", "postpaid"] },
    furnished: { type: Boolean },
    waterAvailable: { type: Boolean },
    electricity: { type: Boolean },
    internet: { type: Boolean },
    parking: { type: Boolean },
    balcony: { type: Boolean },
    ceilingFan: { type: Boolean },
    tiledFloor: { type: Boolean },
}, { _id: false });
const HouseRulesSchema = new mongoose_1.Schema({
    smokingAllowed: { type: Boolean },
    petsAllowed: { type: Boolean },
    quietHours: { type: String },
    visitorsAllowed: { type: Boolean },
}, { _id: false });
const ContactSchema = new mongoose_1.Schema({
    phone: { type: String, required: true },
    whatsapp: { type: String, required: true },
    agentName: { type: String, required: true },
}, { _id: false });
const PropertySchema = new mongoose_1.Schema({
    userId: { type: mongoose_1.Schema.Types.ObjectId, ref: "User", required: true },
    title: { type: String, required: true },
    description: { type: String, required: true },
    images: { type: [String], default: [] },
    videos: { type: [String], default: [] },
    location: { type: GeoJSONPointSchema, required: true },
    type: {
        type: String,
        required: true,
        enum: [
            "apartment",
            "house",
            "studio",
            "office",
            "shop",
            "land",
            "duplex",
            "villa",
        ],
    },
    floorLevel: { type: Number },
    size: { type: String, required: true },
    rentAmount: { type: Number, required: true },
    currency: { type: String, required: true },
    paymentFrequency: { type: String },
    securityDeposit: { type: Number, required: true },
    amenities: { type: AmenitiesSchema },
    houseRules: { type: HouseRulesSchema },
    likeCount: {
        type: Number,
        default: 0,
    },
    dislikeCount: {
        type: Number,
        default: 0,
    },
    contact: { type: ContactSchema, required: true },
    viewCount: { type: Number, default: 0 },
    commentCount: { type: Number, default: 0 },
    averageRating: { type: Number, default: 0.0 },
    reportCount: { type: Number, default: 0 },
    status: { type: Boolean, default: false },
    createdAt: { type: Date },
    expiresAt: { type: Date },
    lastActivatedAt: { type: Date, default: Date.now },
}, { timestamps: true });
PropertySchema.index({ location: "2dsphere" });
PropertySchema.pre("save", function (next) {
    if (!this.expiresAt) {
        const eightWeeks = 8 * 7 * 24 * 60 * 60 * 1000;
        this.expiresAt = new Date(Date.now() + eightWeeks);
    }
    if (!this.lastActivatedAt) {
        this.lastActivatedAt = new Date();
    }
    if (this.type === "land") {
        this.amenities = undefined;
        this.houseRules = undefined;
        this.paymentFrequency = undefined;
        this.floorLevel = undefined;
    }
    next();
});
exports.Property = mongoose_1.default.models.Property ||
    mongoose_1.default.model("Property", PropertySchema);
