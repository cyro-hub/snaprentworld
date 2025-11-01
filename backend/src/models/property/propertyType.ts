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
    name: { type: String, required: true, trim: true },
    active: { type: Boolean, default: true },
  },
  { _id: true }
);

const PropertyTypeSchema = new Schema<PropertyTypeDocument>(
  {
    name: { type: String, required: true, unique: true, trim: true },
    subtypes: { type: [PropertySubTypeSchema], default: [] },
    active: { type: Boolean, default: true },
  },
  { timestamps: true }
);

PropertyTypeSchema.index({ name: 1 });

PropertyTypeSchema.pre<PropertyTypeDocument>("save", function (next) {
  const names = this.subtypes.map((s) => s.name.toLowerCase());
  const unique = new Set(names);
  if (names.length !== unique.size) {
    return next(new Error("Duplicate subtype names are not allowed."));
  }
  next();
});

export const PropertyTypeModel: Model<PropertyTypeDocument> =
  mongoose.models.PropertyType ||
  mongoose.model<PropertyTypeDocument>("PropertyType", PropertyTypeSchema);
