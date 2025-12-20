import { Schema } from "mongoose";

export type ToiletType = "private" | "shared" | "none";
export type BathroomType = "private" | "shared" | "none";
export type KitchenType = "private" | "shared" | "none";
export type MeterType = "prepaid" | "postpaid" | "none";

export interface Essentials {
  electricity: boolean;
  waterAvailable: boolean;
  meterType?: MeterType;
  internet?: boolean;
}

export interface Facilities {
  toilet?: ToiletType;
  bathroom?: BathroomType;
  kitchen?: KitchenType;
}

export interface Features {
  furnished?: boolean;
  parking?: boolean;
  balcony?: boolean;
  ceilingFan?: boolean;
  tiledFloor?: boolean;
}

export interface Amenities {
  essentials?: Essentials;
  facilities?: Facilities;
  features?: Features;
}

export const EssentialsSchema = new Schema<Essentials>(
  {
    electricity: { type: Boolean, default: false },
    waterAvailable: { type: Boolean, default: false },
    meterType: { type: String, enum: ["prepaid", "postpaid", "none"] },
    internet: { type: Boolean, default: false },
  },
  { _id: false }
);

export const FacilitiesSchema = new Schema<Facilities>(
  {
    toilet: { type: String, enum: ["private", "shared", "none"] },
    bathroom: { type: String, enum: ["private", "shared", "none"] },
    kitchen: { type: String, enum: ["private", "shared", "none"] },
  },
  { _id: false }
);

export const FeaturesSchema = new Schema<Features>(
  {
    furnished: { type: Boolean, default: false },
    parking: { type: Boolean, default: false },
    balcony: { type: Boolean, default: false },
    ceilingFan: { type: Boolean, default: false },
    tiledFloor: { type: Boolean, default: false },
  },
  { _id: false }
);

export const AmenitiesSchema = new Schema<Amenities>(
  {
    essentials: { type: EssentialsSchema, default: {} },
    facilities: { type: FacilitiesSchema, default: {} },
    features: { type: FeaturesSchema, default: {} },
  },
  { _id: false }
);
