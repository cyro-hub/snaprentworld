import mongoose, { Schema, Document } from "mongoose";

export interface Quote {
  currency: string;
  country: string;
  countryCode: string;
  rate: number;
  symbol: string;
}

export interface ExchangeRateDocument extends Document {
  success: boolean;
  terms: string;
  privacy: string;
  timestamp: number;
  source: string;
  quotes: Quote[];
  createdAt: Date;
}

const QuoteSchema = new Schema<Quote>(
  {
    currency: { type: String, required: true },
    country: { type: String },
    countryCode: { type: String },
    symbol: { type: String },
    rate: { type: Number, required: true },
  },
  { _id: false }
);

const ExchangeRateSchema = new Schema<ExchangeRateDocument>({
  success: { type: Boolean, required: true },
  terms: { type: String, required: true },
  privacy: { type: String, required: true },
  timestamp: { type: Number, required: true },
  source: { type: String, required: true },
  quotes: { type: [QuoteSchema], required: true },
  createdAt: { type: Date, default: Date.now },
});

const ExchangeRate = mongoose.model<ExchangeRateDocument>(
  "Exchange_rate",
  ExchangeRateSchema
);

export default ExchangeRate;
