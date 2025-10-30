"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const mongoose_1 = require("mongoose");
const placeSchema = new mongoose_1.Schema({
    city: { type: String, required: true, trim: true },
    city_ascii: { type: String, required: true, trim: true },
    lat: { type: Number, required: true },
    lng: { type: Number, required: true },
    country: { type: String, required: true, trim: true },
    iso2: { type: String, required: true, trim: true },
    iso3: { type: String, required: true, trim: true },
    admin_name: { type: String, trim: true },
    capital: { type: String, trim: true },
    population: { type: Number },
    dial_code: { type: String, trim: true },
}, { timestamps: true });
placeSchema.index({ country: 1, city: 1, admin_name: 1 }, { unique: true });
placeSchema.index({ country: 1 });
const Place = (0, mongoose_1.model)("Place", placeSchema);
exports.default = Place;
