import { Schema } from "mongoose";

export interface Contact {
  phone: string;
  whatsapp: string;
  agentName: string;
  email: string;
}

export const ContactSchema = new Schema<Contact>(
  {
    phone: { type: String, required: true },
    whatsapp: { type: String, required: true },
    agentName: { type: String, required: true },
    email: {
      type: String,
      lowercase: true,
      trim: true,
      validate: {
        validator: function (v: string) {
          return /^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$/.test(v);
        },
        message: (props: any) => `${props.value} is not a valid email!`,
      },
    },
  },
  { _id: false }
);
