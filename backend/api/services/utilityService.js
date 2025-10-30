"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __metadata = (this && this.__metadata) || function (k, v) {
    if (typeof Reflect === "object" && typeof Reflect.metadata === "function") return Reflect.metadata(k, v);
};
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.CityServices = void 0;
exports.parseBoolean = parseBoolean;
function parseBoolean(value) {
    const lower = value.toLowerCase();
    if (lower === "true")
        return true;
    if (lower === "false")
        return false;
    return undefined;
}
// import axios from "axios";
// import Bottleneck from "bottleneck";
const tsyringe_1 = require("tsyringe");
const services_1 = require("./services");
const places_1 = __importDefault(require("../models/places"));
// const limiter = new Bottleneck({
//   minTime: 1000,
//   maxConcurrent: 2,
// });
// async function retryWithBackoff(
//   fn: Function,
//   { retries = 4, baseDelay = 500 } = {}
// ) {
//   let attempt = 0;
//   while (true) {
//     try {
//       return await fn();
//     } catch (err: any) {
//       attempt++;
//       if (attempt > retries) throw err;
//       const delay = baseDelay * Math.pow(2, attempt - 1) + Math.random() * 200;
//       console.warn(
//         `Attempt ${attempt} failed: ${err.message}. Retrying in ${Math.round(
//           delay
//         )}ms...`
//       );
//       await new Promise((res) => setTimeout(res, delay));
//     }
//   }
// }
// async function fetchCitiesForCountry(countryName: string): Promise<string[]> {
//   return retryWithBackoff(
//     async () => {
//       const res = await axios.post(
//         "https://countriesnow.space/api/v0.1/countries/cities",
//         { country: countryName },
//         { timeout: 15000 }
//       );
//       if (!res.data || res.data.error) {
//         throw new Error(
//           `API error for ${countryName}: ${JSON.stringify(res.data)}`
//         );
//       }
//       return res.data.data || [];
//     },
//     { retries: 3, baseDelay: 700 }
//   );
// }
// async function saveCities(
//   countryName: string,
//   countryCode: string,
//   dial_code: string,
//   cities: string[]
// ) {
//   if (!Array.isArray(cities) || cities.length === 0) return 0;
//   const bulkOps = cities.map((cityName) => ({
//     updateOne: {
//       filter: { country: countryName, name: cityName },
//       update: {
//         $set: {
//           country: countryName,
//           name: cityName,
//           iso2: countryCode,
//           dialCode: dial_code,
//         },
//       },
//       upsert: true,
//     },
//   }));
//   const result = await City.bulkWrite(bulkOps, { ordered: false });
//   return result.upsertedCount + (result.modifiedCount || 0);
// }
let CityServices = class CityServices extends services_1.Services {
    constructor() {
        super(places_1.default);
    }
};
exports.CityServices = CityServices;
exports.CityServices = CityServices = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [])
], CityServices);
