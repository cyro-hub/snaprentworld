import { Schema } from "mongoose";

export interface Contact {
  phone: string;
  whatsapp: string;
  agentName: string;
}

export const ContactSchema = new Schema<Contact>(
  {
    phone: { type: String, required: true },
    whatsapp: { type: String, required: true },
    agentName: { type: String, required: true },
  },
  { _id: false }
);
