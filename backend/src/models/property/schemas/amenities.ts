import { Schema } from "mongoose";

export type ToiletType = "private" | "shared";
export type BathroomType = "private" | "shared";
export type KitchenType = "private" | "shared";
export type MeterType = "prepaid" | "postpaid";

export interface Amenities {
  toilet: ToiletType;
  bathroom: BathroomType;
  kitchen: KitchenType;
  furnished: boolean;
  waterAvailable: boolean;
  electricity: boolean;
  meterType: MeterType;
  internet: boolean;
  parking: boolean;
  balcony: boolean;
  ceilingFan: boolean;
  tiledFloor: boolean;
}

export const AmenitiesSchema = new Schema<Amenities>(
  {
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
  },
  { _id: false }
);
