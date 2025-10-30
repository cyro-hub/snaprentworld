import mongoose, { Document, Schema, model } from "mongoose";

export interface PlaceDocument extends Document {
  city: string;
  city_ascii: string;
  lat: number;
  lng: number;
  country: string;
  iso2: string;
  iso3: string;
  admin_name: string;
  capital: string;
  population: number;
  dial_code: string;
  createdAt: Date;
  updatedAt: Date;
}

const placeSchema = new Schema<PlaceDocument>(
  {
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
  },
  { timestamps: true }
);

placeSchema.index({ country: 1, city: 1, admin_name: 1 }, { unique: true });
placeSchema.index({ country: 1 });

const Place = model<PlaceDocument>("Place", placeSchema);

export default Place;
