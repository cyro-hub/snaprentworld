import { injectable } from "tsyringe";
import { Services } from "./services";
import { GeoJSONPoint, Location } from "../models/property/schemas/location";
import { ClientSession } from "mongoose";
import { countries, Country } from "country-data";
import getSymbolFromCurrency from "currency-symbol-map";
import { transliterate } from "transliteration";

@injectable()
export class LocationServices extends Services<GeoJSONPoint> {
  constructor() {
    super(Location);
  }

  public createLocation = async (
    data: Partial<GeoJSONPoint>,
    session?: ClientSession
  ): Promise<GeoJSONPoint> => {
    if (!data.coordinates || data.coordinates.length !== 2) {
      throw new Error(
        "Coordinates [lng, lat] are required to create a location."
      );
    }

    const [lng, lat] = data.coordinates;

    let location = await this.model
      .findOne({
        "coordinates.0": lng,
        "coordinates.1": lat,
      })
      .session(session ?? null);

    if (location) return location;

    const response = await fetch(
      `https://maps.googleapis.com/maps/api/geocode/json?latlng=${lat},${lng}&key=${process.env.GOOGLE_MAPS_API_KEY}&language=en
`
    );
    const dataFromGoogle = await response.json();

    const result =
      dataFromGoogle.results.find(
        (r: any) =>
          r.types.includes("street_address") || r.types.includes("premise")
      ) || dataFromGoogle.results[0];

    const components: {
      long_name: string;
      short_name: string;
      types: string[];
    }[] = result.address_components;

    const newLocationData: Partial<GeoJSONPoint> = {
      type: "Point",
      coordinates: [lng, lat],
      formattedAddress: result.formatted_address,
      address: result.formatted_address
        .replace(/^[A-Z0-9+]+\s*/i, "")
        .replace(/^[،,\s]+/, "")
        .trim(),
      placeId: result.place_id,
      country: result.formatted_address
        .replace(/^[A-Z0-9+]+\s*/i, "")
        .replace(/^[،,\s]+/, "")
        .trim()
        .split(",")
        .pop()
        ?.trim(),
      countryCode: components.find((c) => c.types.includes("country"))
        ?.short_name,
      state: this.findAndTransliterate(components, [
        "administrative_area_level_1",
      ]),
      district: this.findAndTransliterate(components, [
        "administrative_area_level_2",
      ]),
      city:
        this.findAndTransliterate(components, ["locality"]) ??
        result.formatted_address
          .replace(/^[A-Z0-9+]+\s*/i, "")
          .replace(/^[،,\s]+/, "")
          .trim(),
      area: this.findAndTransliterate(components, [
        "sublocality",
        "neighborhood",
      ]),
      neighborhood: this.findAndTransliterate(components, ["neighborhood"]),
      block: undefined,
      street: this.findAndTransliterate(components, ["route"]),
      streetNumber: components.find((c) => c.types.includes("street_number"))
        ?.long_name,
      building: undefined,
      postalCode: components.find((c) => c.types.includes("postal_code"))
        ?.long_name,
      landmark: undefined,
      timezone: undefined,
      accuracy: undefined,
    };

    location = new this.model(newLocationData);
    await location.save({ session });

    return location;
  };

  public getLocations = async (
    country?: string,
    city?: string,
    street?: string,
    landmark?: string,
    page: number = 1,
    limit: number = 20
  ) => {
    const query: Record<string, any> = {};

    if (country) query.country = { $regex: `^${country}`, $options: "i" };
    if (city) query.city = { $regex: `^${city}`, $options: "i" };
    if (street) query.street = { $regex: street, $options: "i" };
    if (landmark) query.landmark = { $regex: landmark, $options: "i" };

    const skip = (page - 1) * limit;

    const projection = {
      coordinates: 1,
      country: 1,
      city: 1,
      state: 1,
      street: 1,
      block: 1,
      landmark: 1,
      formattedAddress: 1,
    };

    const [locations, total] = await Promise.all([
      this.model.find(query, projection).skip(skip).limit(limit).lean(),
      this.model.countDocuments(query),
    ]);

    return {
      pagination: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
      locations,
    };
  };

  getCurrencySymbol(countryName?: string) {
    if (!countryName) {
      return { code: "USD", symbol: "$" };
    }

    const safeName = countryName.toLowerCase();
    const list = Object.values(countries) as Country[];

    const country = list.find((c) => {
      if (!c?.name) return false;
      return c.name.toLowerCase() === safeName;
    });

    if (!country || !country.currencies?.length) {
      return { code: "USD", symbol: "$" };
    }

    const currency = country.currencies[0];
    const symbol = getSymbolFromCurrency(currency) || "$";

    return {
      code: currency,
      symbol,
    };
  }

  public getNearbyLocations = async (
    lng: number,
    lat: number,
    maxDistance: number = 5000,
    limit: number = 20
  ) => {
    const locations = await this.model
      .find({
        location: {
          $near: {
            $geometry: { type: "Point", coordinates: [lng, lat] },
            $maxDistance: maxDistance,
          },
        },
      })
      .limit(limit)
      .lean();

    return locations;
  };

  public getCitiesOfACountry = async (
    country: string | null,
    page: number = 1,
    limit: number = 150
  ) => {
    const query: any = { city: { $exists: true, $nin: [null, ""] } };

    if (country) {
      query.country = new RegExp(country.trim(), "i");
    }

    const count = await Location.countDocuments(query);

    if (count <= 500) {
      const cities = await Location.distinct("city", query);
      return { cities, total: count, page: 1, limit: count };
    }

    const cities = await Location.find(query)
      .select("city -_id")
      .skip((page - 1) * limit)
      .limit(limit)
      .lean();

    const cityNames = cities.map((c) => c.city);

    return {
      cities: cityNames,
      pagination: {
        total: count,
        page,
        limit,
      },
    };
  };

  findAndTransliterate = (
    components: any[],
    types: string[]
  ): string | undefined => {
    const component = components.find((c) =>
      types.some((type) => c.types.includes(type))
    );

    if (!component?.long_name) return undefined;

    let { long_name, short_name } = component;

    if (/^[A-Z0-9+]{4,}$/i.test(long_name)) return undefined;

    const translit = transliterate(long_name).trim();

    if (short_name === long_name) {
      return translit;
    }

    if (/^[A-Z0-9+]{4,}$/i.test(short_name)) {
      return translit;
    }

    return `${translit} (${short_name})`;
  };
}
