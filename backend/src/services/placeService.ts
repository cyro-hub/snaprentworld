import { injectable } from "tsyringe";
import { Services } from "./services";
import Place, { PlaceDocument } from "../models/places";

@injectable()
export class PlaceServices extends Services<PlaceDocument> {
  constructor() {
    super(Place);
  }

  public getCities = async (
    country?: string,
    search?: string,
    page: number = 1,
    limit: number = 20
  ) => {
    const query: Record<string, any> = {};

    if (country) {
      query.country = { $regex: `^${country}`, $options: "i" };
    }

    if (search) {
      query.city = { $regex: `^${search}`, $options: "i" };
    }

    const skip = (page - 1) * limit;

    const projection = { city: 1, lng: 1, lat: 1, _id: 0 };

    const [cities, total] = await Promise.all([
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
      cities,
    };
  };
}
