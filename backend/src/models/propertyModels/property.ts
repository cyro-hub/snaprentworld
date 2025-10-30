import mongoose, { Schema, Document, Model, Types } from "mongoose";

type PropertyType =
  | "apartment"
  | "house"
  | "studio"
  | "office"
  | "shop"
  | "land"
  | "duplex"
  | "villa";

type ToiletType = "private" | "shared";
type BathroomType = "private" | "shared";
type KitchenType = "private" | "shared";
type MeterType = "prepaid" | "postpaid";

interface GeoJSONPoint {
  type: "Point";
  coordinates: [number, number];
  city: string;
  country: string;
  block: string;
  street: string;
  landmark: string;
}

interface Amenities {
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

interface HouseRules {
  smokingAllowed: boolean;
  petsAllowed: boolean;
  quietHours: string;
  visitorsAllowed: boolean;
}

interface Contact {
  phone: string;
  whatsapp: string;
  agentName: string;
}

export interface PropertyDocument extends Document {
  userId: Types.ObjectId;
  title: string;
  description: string;
  images: string[];
  videos: string[];
  location: GeoJSONPoint;
  type: PropertyType;
  floorLevel?: number;
  size: string;
  rentAmount: number;
  currency: string;
  paymentFrequency?: string;
  securityDeposit: number;
  amenities?: Amenities;
  likeCount: number;
  dislikeCount: number;
  houseRules?: HouseRules;
  contact: Contact;
  viewCount: number;
  commentCount: number;
  averageRating: number;
  reportCount: number;
  status: boolean;
  createdAt: Date;
  updatedAt: Date;
  expiresAt: Date;
  lastActivatedAt: Date;
}

const GeoJSONPointSchema = new Schema<GeoJSONPoint>(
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

const AmenitiesSchema = new Schema<Amenities>(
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

const HouseRulesSchema = new Schema<HouseRules>(
  {
    smokingAllowed: { type: Boolean },
    petsAllowed: { type: Boolean },
    quietHours: { type: String },
    visitorsAllowed: { type: Boolean },
  },
  { _id: false }
);

const ContactSchema = new Schema<Contact>(
  {
    phone: { type: String, required: true },
    whatsapp: { type: String, required: true },
    agentName: { type: String, required: true },
  },
  { _id: false }
);

const PropertySchema = new Schema<PropertyDocument>(
  {
    userId: { type: Schema.Types.ObjectId, ref: "User", required: true },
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
  },
  { timestamps: true }
);

PropertySchema.index({ location: "2dsphere" });

PropertySchema.pre<PropertyDocument>("save", function (next) {
  if (!this.expiresAt) {
    const eightWeeks = 8 * 7 * 24 * 60 * 60 * 1000;
    this.expiresAt = new Date(Date.now() + eightWeeks);
  }

  if (!this.lastActivatedAt) {
    this.lastActivatedAt = new Date();
  }

  if (this.type === "land") {
    this.amenities = undefined as any;
    this.houseRules = undefined as any;
    this.paymentFrequency = undefined as any;
    this.floorLevel = undefined as any;
  }

  next();
});

export const Property: Model<PropertyDocument> =
  mongoose.models.Property ||
  mongoose.model<PropertyDocument>("Property", PropertySchema);
