import mongoose, { Model, Schema } from "mongoose";

export interface GeoJSONPoint {
  _id: mongoose.Types.ObjectId;

  type: "Point";
  coordinates: [number, number]; // [lng, lat]

  // Basic
  country?: string;
  countryCode?: string;
  city?: string;

  // Worldwide compatible regional fields
  state?: string; // state / province / governorate
  district?: string; // municipality / region
  area?: string; // sublocality / town / community
  neighborhood?: string; // widely used in US, UK, UAE, etc.
  block?: string; // Kuwait & GCC

  address: string;

  // Street-level details
  street?: string;
  streetNumber?: string;
  building?: string;

  // Extra metadata
  postalCode?: string;
  landmark?: string;
  formattedAddress?: string;
  placeId?: string; // from Google Maps / LocationIQ
  timezone?: string;
  accuracy?: number; // GPS accuracy in meters
}

export const GeoJSONPointSchema = new Schema<GeoJSONPoint>({
  type: {
    type: String,
    enum: ["Point"],
    required: true,
    default: "Point",
  },
  coordinates: {
    type: [Number],
    required: true,
    validate: {
      validator: (arr: number[]) => arr.length === 2,
      message: "Coordinates must be [lng, lat]",
    },
  },

  // Basic address
  country: String,
  countryCode: String,
  city: String,

  // Region-level fields (global compatibility)
  state: String,
  district: String,
  area: String,
  neighborhood: String,
  block: String,
  address: String,

  // Street-level fields
  street: String,
  streetNumber: String,
  building: String,

  // Extra metadata
  postalCode: String,
  landmark: String,
  formattedAddress: String,
  placeId: String,
  timezone: String,
  accuracy: Number,
});

export const Location: Model<GeoJSONPoint> =
  mongoose.models.Location ||
  mongoose.model<GeoJSONPoint>("Location", GeoJSONPointSchema);
