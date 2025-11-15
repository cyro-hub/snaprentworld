import mongoose, { Schema, Document, Model, Types } from "mongoose";

export interface PropertySubType {
  _id: Types.ObjectId;
  name: string;
  active: boolean;
}

export interface PropertyTypeDocument extends Document {
  name: string;
  subtypes: PropertySubType[];
  active: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const PropertySubTypeSchema = new Schema<PropertySubType>(
  {
    _id: {
      type: Schema.Types.ObjectId,
      default: () => new mongoose.Types.ObjectId(),
    },
    name: { type: String, required: true, trim: true },
    active: { type: Boolean, default: true },
  },
  { _id: false }
);

const PropertyTypeSchema = new Schema<PropertyTypeDocument>(
  {
    name: { type: String, required: true, unique: true, trim: true },
    subtypes: { type: [PropertySubTypeSchema], default: [] },
    active: { type: Boolean, default: true },
  },
  { timestamps: true }
);

// 🧩 Prevent duplicate subtype names
PropertyTypeSchema.pre<PropertyTypeDocument>("save", function (next) {
  const names = this.subtypes.map((s) => s.name.toLowerCase().trim());
  const uniqueNames = new Set(names);

  if (names.length !== uniqueNames.size) {
    return next(new Error("Duplicate subtype names are not allowed."));
  }

  next();
});

export const PropertyTypeModel: Model<PropertyTypeDocument> =
  mongoose.models.PropertyType ||
  mongoose.model<PropertyTypeDocument>("Property_type", PropertyTypeSchema);
