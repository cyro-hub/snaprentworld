import mongoose, { Document, Schema, model } from "mongoose";

export interface PlaceDocument extends Document {
  city: string;
  city_ascii: string;
  lat: number;
  lng: number;
  country: string;
  iso2: string;
  iso3: string;
  admin_name?: string;
  capital?: string;
  population?: number;
  dial_code?: string;
  createdAt: Date;
  updatedAt: Date;
}

const placeSchema = new Schema<PlaceDocument>(
  {
    city: { type: String, required: [true, "City is required"], trim: true },
    city_ascii: {
      type: String,
      required: [true, "City ASCII is required"],
      trim: true,
    },
    // lat: {
    //   type: Number,
    //   required: [true, "Latitude is required"],
    //   min: [-90, "Latitude must be >= -90"],
    //   max: [90, "Latitude must be <= 90"],
    // },
    // lng: {
    //   type: Number,
    //   required: [true, "Longitude is required"],
    //   min: [-180, "Longitude must be >= -180"],
    //   max: [180, "Longitude must be <= 180"],
    // },
    country: {
      type: String,
      required: [true, "Country is required"],
      trim: true,
    },
    // iso2: {
    //   type: String,
    //   required: [true, "ISO2 code is required"],
    //   trim: true,
    //   uppercase: true,
    // },
    // iso3: {
    //   type: String,
    //   required: [true, "ISO3 code is required"],
    //   trim: true,
    //   uppercase: true,
    // },
    // admin_name: { type: String, trim: true },
    // capital: { type: String, trim: true },
    // population: { type: Number, min: [0, "Population cannot be negative"] },
    dial_code: { type: String, trim: true },
  },
  { timestamps: true }
);

// Indexes
placeSchema.index({ country: 1, city: 1, admin_name: 1 }, { unique: true });
placeSchema.index({ country: 1 });

const Place = model<PlaceDocument>("Place", placeSchema);

export default Place;
