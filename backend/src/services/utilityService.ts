export function parseBoolean(value: any): boolean | undefined {
  const lower = value.toLowerCase();
  if (lower === "true") return true;
  if (lower === "false") return false;
  return undefined;
}

// import axios from "axios";
// import Bottleneck from "bottleneck";
import { injectable } from "tsyringe";
import { Services } from "./services";
import Place, { PlaceDocument } from "../models/places";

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

@injectable()
export class CityServices extends Services<PlaceDocument> {
  constructor() {
    super(Place);
  }

  //   async fetchAndUpdateCities(
  //     countries: { code: string; name: string; dial_code: string }[]
  //   ) {
  //     if (!countries || countries.length === 0) return;

  //     console.log(countries);

  //     const tasks = countries.map((country) =>
  //       limiter.schedule(async () => {
  //         console.log(`Starting fetch for ${country.name}`);
  //         try {
  //           const cities = await fetchCitiesForCountry(country.name);
  //           console.log(`Fetched ${cities.length} cities for ${country.name}`);

  //           //   const saved = await saveCities(
  //           //     country.name,
  //           //     country.code,
  //           //     country.dial_code,
  //           //     cities
  //           //   );
  //           //   console.log(`Saved ${saved} records for ${country.name}`);
  //         } catch (err: any) {
  //           console.error(`Failed for ${country.name}: ${err.message}`);
  //         }
  //       })
  //     );

  //     await Promise.all(tasks);
  //     console.log("All countries processed!");
  //   }

  //   async addDialCodesToCities(
  //     countries: { code: string; name: string; dial_code: string }[]
  //   ) {
  //     if (!countries || countries.length === 0) return;

  //     try {
  //       const bulkOps = countries.map((country) => ({
  //         updateMany: {
  //           filter: { country: { $regex: new RegExp(`^${country.name}$`, "i") } },
  //           update: { $set: { dial_code: country.dial_code } },
  //         },
  //       }));

  //       if (bulkOps.length > 0) {
  //         const result = await Place.bulkWrite(bulkOps);
  //         console.log(
  //           `Dial codes updated for ${Object.keys(result).length} countries.`
  //         );
  //       }
  //     } catch (err: any) {
  //       console.error("Failed to update dial codes:", err.message);
  //     }
  //   }
}
