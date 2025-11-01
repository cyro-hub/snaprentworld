import mongoose, { Document, Schema, model, Types } from "mongoose";
import bcrypt from "bcryptjs";

export interface UserDocument extends Document {
  _id: string;
  email: string;
  password: string;
  fullName: string;
  uploadedProperties: Types.ObjectId[];
  isActive: boolean;
  provider: "google" | "local";
  googleId?: string;
  image?: string;
  refreshToken?: string;
  isVerified: boolean;
  comparePassword(password: string): Promise<boolean>;
  createdAt: Date;
  updatedAt: Date;
  phone?: string;
}

const userSchema = new Schema<UserDocument>(
  {
    email: {
      type: String,
      required: [true, "Email is required"],
      unique: true,
      lowercase: true,
      trim: true,
      validate: {
        validator: function (v: string) {
          return /^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$/.test(v);
        },
        message: (props: any) => `${props.value} is not a valid email!`,
      },
    },
    password: {
      type: String,
      required: [true, "Password is required"],
      minlength: [6, "Password must be at least 6 characters long"],
    },
    fullName: {
      type: String,
      required: [true, "Full name is required"],
      trim: true,
    },
    refreshToken: {
      type: String,
    },
    phone: {
      type: String,
      validate: {
        validator: function (v: string) {
          return !v || /^[0-9]{7,15}$/.test(v);
        },
        message: (props: any) => `${props.value} is not a valid phone number!`,
      },
    },
    image: {
      type: String,
    },
    googleId: {
      type: String,
    },
    uploadedProperties: [
      {
        type: Schema.Types.ObjectId,
        ref: "Property",
      },
    ],
    isActive: {
      type: Boolean,
      default: true,
    },
    isVerified: {
      type: Boolean,
      default: true,
    },
    provider: {
      type: String,
      enum: {
        values: ["google", "local"],
        message: "Provider must be either 'google' or 'local'",
      },
      required: [true, "Provider is required"],
    },
  },
  {
    timestamps: true,
  }
);

// Indexes
userSchema.index({ googleId: 1 });
userSchema.index({ uploadedProperties: 1 });
userSchema.index({ isActive: 1, isVerified: 1 });

// Password hashing
userSchema.pre("save", async function (next) {
  if (!this.isModified("password")) return next();
  this.password = await bcrypt.hash(this.password, 10);
  next();
});

// Password comparison method
userSchema.methods.comparePassword = function (
  password: string
): Promise<boolean> {
  return bcrypt.compare(password, this.password);
};

export const User = model<UserDocument>("User", userSchema);
