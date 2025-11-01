import mongoose, { Schema, Document, Model } from "mongoose";
import { GeoJSONPoint, GeoJSONPointSchema } from "./schemas/location";
import { Amenities, AmenitiesSchema } from "./schemas/amenities";
import { HouseRules, HouseRulesSchema } from "./schemas/houseRules";
import { Contact, ContactSchema } from "./schemas/contact";
import { PropertyTypeModel } from "./propertyType";

export type PropertyCategory = "rent" | "sale";
export type PropertyStatus = "available" | "occupied" | "sold" | "pending";

export interface PropertyDocument extends Document {
  userId: mongoose.Types.ObjectId;
  category: PropertyCategory;
  typeId: mongoose.Types.ObjectId;
  propertySubTypeId?: mongoose.Types.ObjectId;
  title: string;
  description: string;
  images: string[];
  videos: string[];
  location: GeoJSONPoint;
  floorLevel?: number;
  size: string;
  bedrooms?: number;
  bathrooms?: number;
  livingRooms?: number;
  balconies?: number;
  yearBuilt?: number;
  rentAmount: number;
  currency: string;
  paymentFrequency?: string;
  securityDeposit: number;
  negotiable?: boolean;
  featured?: boolean;
  amenities?: Amenities;
  houseRules?: HouseRules;
  likeCount: number;
  dislikeCount: number;
  contact: Contact;
  viewCount: number;
  commentCount: number;
  averageRating: number;
  reportCount: number;
  status: PropertyStatus;
  createdAt: Date;
  updatedAt: Date;
  expiresAt: Date;
  lastActivatedAt: Date;
}

const PropertySchema = new Schema<PropertyDocument>(
  {
    userId: { type: Schema.Types.ObjectId, ref: "User", required: true },

    category: {
      type: String,
      enum: ["rent", "sale"],
      required: true,
    },

    typeId: {
      type: Schema.Types.ObjectId,
      ref: "PropertyType",
      required: true,
    },

    propertySubTypeId: {
      type: Schema.Types.ObjectId,
      ref: "PropertyType",
      validate: {
        validator: async function (
          this: PropertyDocument,
          value: mongoose.Types.ObjectId
        ) {
          if (!value) return true;
          const typeDoc = await PropertyTypeModel.findById(this.typeId);
          return !!typeDoc?.subtypes?.some((sub) => sub._id.equals(value));
        },
        message: function (props: any) {
          return `${props.value} is not a valid subtype for property type.`;
        },
      },
    },

    title: { type: String, required: true, minlength: 5, maxlength: 200 },
    description: {
      type: String,
      required: true,
      minlength: 20,
      maxlength: 2000,
    },

    images: {
      type: [String],
      default: [],
      validate: {
        validator: (v: string[]) =>
          v.every((url) => /^https?:\/\/.+\.(jpg|jpeg|png|webp)$/i.test(url)),
        message:
          "All images must be valid URLs ending with jpg, jpeg, png, or webp",
      },
    },

    videos: {
      type: [String],
      default: [],
      validate: {
        validator: (v: string[]) =>
          v.every((url) => /^https?:\/\/.+\.(mp4|mov|avi)$/i.test(url)),
        message: "All videos must be valid URLs ending with mp4, mov, or avi",
      },
    },

    location: { type: GeoJSONPointSchema, required: true },

    floorLevel: { type: Number, min: 0 },
    size: { type: String, required: true },
    bedrooms: { type: Number, min: 0 },
    bathrooms: { type: Number, min: 0 },
    livingRooms: { type: Number, min: 0 },
    balconies: { type: Number, min: 0 },
    yearBuilt: { type: Number, min: 1800, max: new Date().getFullYear() },

    rentAmount: { type: Number, required: true, min: 0 },
    currency: { type: String, required: true, maxlength: 5 },
    paymentFrequency: {
      type: String,
      enum: ["daily", "weekly", "monthly", "yearly"],
    },
    securityDeposit: { type: Number, required: true, min: 0 },
    negotiable: { type: Boolean, default: false },
    featured: { type: Boolean, default: false },

    amenities: { type: AmenitiesSchema },
    houseRules: { type: HouseRulesSchema },

    likeCount: { type: Number, default: 0, min: 0 },
    dislikeCount: { type: Number, default: 0, min: 0 },
    viewCount: { type: Number, default: 0, min: 0 },
    commentCount: { type: Number, default: 0, min: 0 },
    averageRating: { type: Number, default: 0, min: 0, max: 5 },
    reportCount: { type: Number, default: 0, min: 0 },

    contact: { type: ContactSchema, required: true },

    status: {
      type: String,
      enum: ["available", "occupied", "sold", "pending"],
      default: "available",
    },

    createdAt: { type: Date },
    updatedAt: { type: Date },
    expiresAt: { type: Date },
    lastActivatedAt: { type: Date, default: Date.now },
  },
  { timestamps: true }
);

PropertySchema.index({ location: "2dsphere" });
PropertySchema.index({ typeId: 1 });
PropertySchema.index({ propertySubTypeId: 1 });
PropertySchema.index({ rentAmount: 1 });
PropertySchema.index({ "location.country": 1, "location.city": 1 });
PropertySchema.index({ status: 1 });
PropertySchema.index({ title: "text", description: "text" });

PropertySchema.pre<PropertyDocument>("save", async function (next) {
  if (!this.expiresAt) {
    const eightWeeks = 8 * 7 * 24 * 60 * 60 * 1000;
    this.expiresAt = new Date(Date.now() + eightWeeks);
  }

  if (!this.lastActivatedAt) {
    this.lastActivatedAt = new Date();
  }

  if (!this.propertySubTypeId) {
    const typeDoc = await PropertyTypeModel.findById(this.typeId);
    if (typeDoc?.subtypes?.length) {
      this.propertySubTypeId = typeDoc.subtypes[0]._id;
    }
  }

  const typeDoc = await PropertyTypeModel.findById(this.typeId);
  if (typeDoc?.name?.toLowerCase() === "land") {
    this.amenities = undefined as any;
    this.houseRules = undefined as any;
    this.paymentFrequency = undefined as any;
    this.floorLevel = undefined as any;
    this.bedrooms = undefined as any;
    this.bathrooms = undefined as any;
  }

  next();
});

export const Property: Model<PropertyDocument> =
  mongoose.models.Property ||
  mongoose.model<PropertyDocument>("Property", PropertySchema);
