import { Schema } from "mongoose";

export interface GeoJSONPoint {
  type: "Point";
  coordinates: [number, number];
  city: string;
  country: string;
  block: string;
  street: string;
  landmark: string;
}

export const GeoJSONPointSchema = new Schema<GeoJSONPoint>(
  {
    type: { type: String, enum: ["Point"], required: true, default: "Point" },
    coordinates: {
      type: [Number],
      required: true,
      validate: {
        validator: (arr: number[]) => arr.length === 2,
        message: "Coordinates must be [lng, lat]",
      },
    },
    country: { type: String },
    city: { type: String },
    block: { type: String },
    street: { type: String },
    landmark: { type: String },
  },
  { _id: false }
);
