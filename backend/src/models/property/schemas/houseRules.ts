import { Schema } from "mongoose";

export interface HouseRules {
  smokingAllowed: boolean;
  petsAllowed: boolean;
  quietHours: string;
  visitorsAllowed: boolean;
}

export const HouseRulesSchema = new Schema<HouseRules>(
  {
    smokingAllowed: { type: Boolean },
    petsAllowed: { type: Boolean },
    quietHours: { type: String },
    visitorsAllowed: { type: Boolean },
  },
  { _id: false }
);
