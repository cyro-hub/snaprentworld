import { injectable } from "tsyringe";
import { Services } from "../services";
import { Property, PropertyDocument } from "../../models/property/property";
import { User } from "../../models/user";
import mongoose, { Types } from "mongoose";
import TransactionManager from "../../managers/transactionManager";
import { PropertyViewing } from "../../models/property/propertyViewing";
import { PropertyReport } from "../../models/property/propertyReport";
import { TokenServices } from "../tokenService";
import { Token } from "../../models/token";
import Place from "../../models/places";
import Fuse from "fuse.js";

@injectable()
export class PropertyServices extends Services<PropertyDocument> {
  constructor(
    protected transactionManager: TransactionManager,
    private tokenService: TokenServices
  ) {
    super(Property);
  }

  public createProperty = async (
    args: Partial<PropertyDocument>,
    userId: string
  ): Promise<PropertyDocument> => {
    return this.transactionManager.withTransaction(async () => {
      const session = this.transactionManager.session;

      const user = await User.findById(userId ?? args.userId).session(session);
      if (!user) throw new Error("User not found");

      const updatedToken = await Token.findOneAndUpdate(
        {
          userId: new Types.ObjectId(userId ?? args.userId),
          balance: { $gt: 0 },
        },
        [
          {
            $set: {
              usedQuantity: { $add: ["$usedQuantity", 1] },
              balance: {
                $subtract: ["$totalPurchased", { $add: ["$usedQuantity", 1] }],
              },
            },
          },
        ],
        { new: true, session }
      );

      if (!updatedToken)
        throw new Error(
          "No available tokens left. Please purchase one to continue."
        );

      const tempProperty = new this.model(args);
      const validationError = tempProperty.validateSync();
      if (validationError) throw validationError;

      const [createdProperty] = await this.model.create([args], { session });
      const propertyId = createdProperty._id;

      user.uploadedProperties.push(propertyId as Types.ObjectId);
      await user.save({ session });

      const { country, city } = createdProperty.location;
      const cityExists = await Place.exists({ country, city }).session(session);

      if (!cityExists) {
        const basePlace = await Place.findOne({ country })
          .lean()
          .session(session);

        const placeData = basePlace
          ? {
              ...basePlace,
              _id: undefined,
              city,
              city_ascii: city,
              createdAt: new Date(),
              updatedAt: new Date(),
            }
          : { country, city, createdAt: new Date(), updatedAt: new Date() };

        await Place.create([placeData], { session });
      }

      return createdProperty;
    });
  };

  public uploadPropertyMedia = async ({
    _id,
    files,
  }: {
    _id: string;
    files: { url: string; type: "images" | "videos" }[];
  }) => {
    const propertyId = this.validateObjectId(_id);
    const property = await this.model.findById(propertyId);
    if (!property) throw new Error("Property not found");

    if (!files?.length) return property;

    const imageUrls: string[] = [];
    const videoUrls: string[] = [];

    for (const f of files) {
      if (f.type === "images") {
        if (!/^https?:\/\/.+\.(jpg|jpeg|png|webp)$/i.test(f.url))
          throw new Error(`Invalid image URL: ${f.url}`);
        imageUrls.push(f.url);
      } else if (f.type === "videos") {
        if (!/^https?:\/\/.+\.(mp4|mov|avi)$/i.test(f.url))
          throw new Error(`Invalid video URL: ${f.url}`);
        videoUrls.push(f.url);
      }
    }

    property.images ??= [];
    property.videos ??= [];

    const existingImages = new Set(property.images);
    const existingVideos = new Set(property.videos);

    const newImages = imageUrls.filter((url) => !existingImages.has(url));
    const newVideos = videoUrls.filter((url) => !existingVideos.has(url));

    if (newImages.length > 0) property.images.push(...newImages);
    if (newVideos.length > 0) property.videos.push(...newVideos);

    // Set status to 'available' if not already
    if (!property.status || property.status === "pending") {
      property.status = "available";
    }

    if (newImages.length > 0 || newVideos.length > 0) {
      await property.save();
    }

    return property;
  };

  public updateProperty = async (
    _id: string,
    args: Partial<PropertyDocument>
  ): Promise<PropertyDocument | null> => {
    this.validateObjectId(_id);

    const updatedProperty = await this.model.findByIdAndUpdate(_id, args, {
      new: true,
      runValidators: true,
    });

    return updatedProperty;
  };

  public updateLastActivatedAt = async (
    _id: string,
    userId: string
  ): Promise<PropertyDocument | null> => {
    return this.transactionManager.withTransaction(async () => {
      const session = this.transactionManager.session;

      const validatedPropertyId = this.validateObjectId(_id);

      const validatedUserId = this.validateObjectId(userId);

      const updatedToken = await Token.findOneAndUpdate(
        {
          userId: new Types.ObjectId(validatedUserId),
          balance: { $gt: 0 },
        },
        [
          {
            $set: {
              usedQuantity: { $add: ["$usedQuantity", 1] },
              balance: {
                $subtract: ["$totalPurchased", { $add: ["$usedQuantity", 1] }],
              },
            },
          },
        ],
        { new: true, session }
      );

      if (!updatedToken)
        throw new Error(
          "No available tokens left. Please purchase one to continue."
        );

      const eightWeeks = 8 * 7 * 24 * 60 * 60 * 1000;
      const expiresAt = new Date(Date.now() + eightWeeks);

      const args = {
        lastActivatedAt: new Date(),
        expiresAt,
      };

      const updatedProperty = await this.model.findByIdAndUpdate(
        validatedPropertyId,
        args,
        {
          new: true,
          runValidators: true,
          session,
        }
      );

      return updatedProperty;
    });
  };

  public getProperty = async (_id: string) => {
    this.validateObjectId(_id);

    const propertyId = new mongoose.Types.ObjectId(_id);

    const pipeline = [
      { $match: { _id: propertyId } },

      {
        $lookup: {
          from: "property_types",
          localField: "typeId",
          foreignField: "_id",
          as: "typeInfo",
        },
      },
      {
        $unwind: { path: "$typeInfo", preserveNullAndEmptyArrays: true },
      },

      {
        $addFields: {
          type: { $ifNull: ["$typeInfo.name", "N/A"] },
          subType: {
            $let: {
              vars: {
                matchedSub: {
                  $first: {
                    $filter: {
                      input: "$typeInfo.subtypes",
                      as: "sub",
                      cond: { $eq: ["$$sub._id", "$subTypeId"] },
                    },
                  },
                },
              },
              in: { $ifNull: ["$$matchedSub.name", "N/A"] },
            },
          },
        },
      },

      {
        $project: {
          userId: 0,
          typeInfo: 0,
          typeId: 0,
          subTypeId: 0,
        },
      },
    ];

    const result = await Property.aggregate(pipeline);

    if (!result || result.length === 0) return null;

    return result[0];
  };

  public getOwnersProperties = async ({
    userId,
    page,
    limit,
    from,
    to,
    type,
    status,
  }: {
    userId: string;
    page: number;
    limit: number;
    from?: string; // or Date
    to?: string; // or Date
    type?: string;
    status?: boolean;
  }) => {
    this.validateObjectId(userId);

    const skip = (page - 1) * limit;

    // Build filter dynamically
    const filter: any = { userId };

    if (from || to) {
      filter.createdAt = {};
      if (from) filter.createdAt.$gte = new Date(from);
      if (to) filter.createdAt.$lte = new Date(to);
    }

    if (type) filter.type = type;
    if (status !== undefined) filter.status = status;

    const [properties, total] = await Promise.all([
      this.model
        .find(filter)
        .select({
          title: 1,
          description: 1,
          rentAmount: 1,
          location: 1,
          contact: 1,
          images: { $slice: 1 },
          status: 1,
          type: 1,
          createdAt: 1,
        })
        .skip(skip)
        .limit(limit)
        .sort({ createdAt: -1 }),

      this.model.countDocuments(filter),
    ]);
    return {
      data: properties,
      pagination: {
        page,
        limit,
        totalPages: Math.ceil(total / limit),
        total,
      },
    };
  };

  public searchPropertiesWithFilters = async (
    query: {
      page?: number;
      limit?: number;
      city?: string;
      country?: string;
      search?: string;
      subTypes?: string[];
      category?: string; // "rent" or "sale"
      minRent?: number;
      maxRent?: number;
      currency?: string;
      paymentFrequency?: string; // daily, weekly, monthly, yearly
      negotiable?: boolean;
      bedrooms?: number;
      bathrooms?: number;
      livingRooms?: number;
      balconies?: number;
      floorLevel?: number;
      yearBuilt?: number;
      waterAvailable?: boolean;
      electricity?: boolean;
      parking?: boolean;
      furnished?: boolean;
      internet?: boolean;
      airConditioning?: boolean;
      balcony?: boolean;
      ceilingFan?: boolean;
      tiledFloor?: boolean;
      meterType?: string;
      postedAfter?: string;
      sortBy?: string;
      toilet?: "private" | "shared";
      bathroomType?: "private" | "shared";
      kitchen?: "private" | "shared";
      userId?: string;
    },
    ip?: string
  ) => {
    const {
      page = 1,
      limit = 10,
      city,
      country,
      search,
      subTypes,
      category,
      minRent,
      maxRent,
      currency,
      paymentFrequency,
      negotiable,
      bedrooms,
      bathrooms,
      livingRooms,
      balconies,
      floorLevel,
      yearBuilt,
      waterAvailable,
      electricity,
      parking,
      furnished,
      internet,
      airConditioning,
      balcony,
      ceilingFan,
      tiledFloor,
      meterType,
      postedAfter,
      sortBy,
      toilet,
      bathroomType,
      kitchen,
      userId,
    } = query;

    const filters: any = { status: "available" };

    if (search) filters.$text = { $search: search };

    if (category) filters.category = category;

    if (minRent && maxRent) {
      filters.rentAmount = { $gte: Number(minRent), $lte: Number(maxRent) };
    } else if (minRent) {
      filters.rentAmount = { $gte: Number(minRent) };
    } else if (maxRent) {
      filters.rentAmount = { $lte: Number(maxRent) };
    }

    if (currency) filters.currency = currency;
    if (paymentFrequency) filters.paymentFrequency = paymentFrequency;
    if (negotiable !== undefined) filters.negotiable = negotiable;

    if (subTypes && subTypes.length > 0) {
      const subTypeId = subTypes.map((id) => new mongoose.Types.ObjectId(id));
      filters.subTypeId = { $in: subTypeId };
    }

    if (bedrooms) filters.bedrooms = bedrooms;
    if (bathrooms) filters.bathrooms = bathrooms;
    if (livingRooms) filters.livingRooms = livingRooms;
    if (balconies) filters.balconies = balconies;
    if (floorLevel) filters.floorLevel = floorLevel;
    if (yearBuilt) filters.yearBuilt = yearBuilt;

    const amenities = {
      waterAvailable,
      electricity,
      parking,
      furnished,
      internet,
      airConditioning,
      balcony,
      ceilingFan,
      tiledFloor,
      meterType,
      toilet,
      bathroom: bathroomType,
      kitchen,
    };

    for (const [key, value] of Object.entries(amenities)) {
      if (value !== undefined && value !== null && value !== "") {
        filters[`amenities.${key}`] = value;
      }
    }

    if (country) filters["location.country"] = country;
    if (city) filters["location.city"] = city;

    if (postedAfter) {
      filters.createdAt = { $gte: new Date(postedAfter) };
    }

    let reportedIds: string[] = [];
    if (userId || ip) {
      const reports = await PropertyReport.find(
        {
          ...(userId ? { userId } : {}),
          ...(ip ? { ip } : {}),
        },
        { propertyId: 1 }
      ).lean();

      reportedIds = reports.map((r) => r.propertyId.toString());
      if (reportedIds.length > 0) filters._id = { $nin: reportedIds };
    }

    let sort: Record<string, 1 | -1> = { createdAt: -1 };

    switch (sortBy) {
      case "oldest":
        sort = { createdAt: 1 };
        break;
      case "price_asc":
        sort = { amount: 1 };
        break;
      case "price_desc":
        sort = { amount: -1 };
        break;
      default:
        sort = { createdAt: -1 };
    }

    let properties = await Property.aggregate([
      { $match: filters },

      { $sort: sort },
      { $limit: limit },

      {
        $lookup: {
          from: "property_types",
          localField: "typeId",
          foreignField: "_id",
          as: "typeInfo",
        },
      },
      {
        $unwind: {
          path: "$typeInfo",
          preserveNullAndEmptyArrays: true,
        },
      },
      {
        $addFields: {
          type: {
            $ifNull: ["$typeInfo.name", "N/A"],
          },
          subType: {
            $let: {
              vars: {
                matchedSub: {
                  $first: {
                    $filter: {
                      input: "$typeInfo.subtypes",
                      as: "sub",
                      cond: {
                        $eq: ["$$sub._id", "$subTypeId"],
                      },
                    },
                  },
                },
              },
              in: {
                $ifNull: ["$$matchedSub.name", "N/A"],
              },
            },
          },
        },
      },
      {
        $project: {
          title: 1,
          description: 1,
          amount: 1,
          currency: 1,
          paymentFrequency: 1,
          location: 1,
          images: 1,
          createdAt: 1,
          type: 1,
          subType: 1,
          size: 1,
          averageRating: 1,
        },
      },
    ]);

    if (city && properties.length > 0) {
      const fuse = new Fuse(properties, {
        keys: ["location.city", "location.country", "title", "description"],
        threshold: 0.3,
      });

      const fuseResults = fuse.search(city);
      if (fuseResults.length > 0) {
        properties = fuseResults.map((r) => r.item);
      }
    }

    const propertyIds = properties.map((p) => p._id.toString());
    let viewedSet = new Set<string>();

    if (propertyIds.length > 0) {
      const viewQuery: any = { propertyId: { $in: propertyIds } };
      if (userId) viewQuery.userId = userId;
      else if (ip) viewQuery.ip = ip;

      const views = await PropertyViewing.find(viewQuery, {
        propertyId: 1,
      }).lean();

      viewedSet = new Set(views.map((v) => v.propertyId.toString()));
    }

    const updatedProperties = properties.map((prop) => ({
      ...prop,
      hasViewed: viewedSet.has(prop._id.toString()),
    }));

    const total = updatedProperties.length;
    const paginated = updatedProperties.slice((page - 1) * limit, page * limit);

    return {
      data: paginated,
      pagination: {
        page,
        limit,
        totalPages: Math.ceil(total / limit),
        total,
      },
    };
  };

  public getNearByProperties = async (
    lat?: number,
    lon?: number,
    userId?: string,
    ip?: string
  ) => {
    const pipeline: any[] = [];

    if (lat !== undefined && lon !== undefined) {
      pipeline.push({
        $geoNear: {
          near: { type: "Point", coordinates: [lon, lat] },
          distanceField: "distance",
          maxDistance: 100 * 1000,
          spherical: true,
        },
      });
    }

    pipeline.push({
      $match: {
        status: "available",
        videos: { $exists: true, $ne: [], $not: { $size: 0 } },
        images: { $exists: true, $ne: [], $not: { $size: 0 } },
      },
    });

    if (userId) {
      pipeline.push({
        $match: { userId: { $ne: userId } },
      });
    }

    if (userId || ip) {
      const reports = await PropertyReport.find(
        {
          ...(userId ? { userId } : {}),
          ...(ip ? { ip } : {}),
        },
        { propertyId: 1 }
      ).lean();

      const reportedIds = reports.map((r) => r.propertyId);
      if (reportedIds.length > 0) {
        pipeline.push({
          $match: { _id: { $nin: reportedIds } },
        });
      }
    }

    pipeline.push(
      {
        $lookup: {
          from: "property_types",
          localField: "typeId",
          foreignField: "_id",
          as: "typeInfo",
        },
      },
      {
        $unwind: {
          path: "$typeInfo",
          preserveNullAndEmptyArrays: true,
        },
      }
    );

    pipeline.push({
      $addFields: {
        type: {
          $ifNull: ["$typeInfo.name", "N/A"],
        },
        subType: {
          $let: {
            vars: {
              matchedSub: {
                $first: {
                  $filter: {
                    input: "$typeInfo.subtypes",
                    as: "sub",
                    cond: { $eq: ["$$sub._id", "$subTypeId"] },
                  },
                },
              },
            },
            in: { $ifNull: ["$$matchedSub.name", "N/A"] },
          },
        },
      },
    });

    pipeline.push(
      { $sort: { createdAt: -1 } },
      { $limit: 15 },
      {
        $project: {
          _id: 1,
          subType: 1,
          title: 1,
          amount: 1,
          images: 1,
          createdAt: 1,
          distance: 1,
          currency: 1,
        },
      }
    );

    const properties = await Property.aggregate(pipeline);
    return properties;
  };

  public async searchPropertiesWithGeospatial({
    lng,
    lat,
    subTypes,
    maxDistanceInMeters = 5000,
    searchQuery,
    propertyType,
    ip,
    userId,
  }: {
    lng: number;
    lat: number;
    subTypes?: string[];
    maxDistanceInMeters?: number;
    searchQuery?: string;
    propertyType?: string;
    ip?: string;
    userId?: string;
  }) {
    if (
      typeof lng !== "number" ||
      typeof lat !== "number" ||
      isNaN(lng) ||
      isNaN(lat)
    ) {
      throw new Error("Invalid longitude or latitude");
    }

    let reportedIds: string[] = [];

    // Fetch reported properties only when needed
    if (userId || ip) {
      const reports = await PropertyReport.find(
        {
          ...(userId ? { userId } : {}),
          ...(ip ? { ip } : {}),
        },
        { propertyId: 1 }
      ).lean();

      reportedIds = reports.map((r) => r.propertyId.toString());
    }

    const pipeline: any[] = [
      {
        $geoNear: {
          near: { type: "Point", coordinates: [lng, lat] },
          distanceField: "dist.calculated",
          maxDistance: maxDistanceInMeters,
          spherical: true,
        },
      },
    ];

    const matchConditions: any[] = [];

    // ✅ FIXED: subTypes now correctly added into match conditions
    if (subTypes && subTypes.length > 0) {
      const subtypeObjectIds = subTypes.map(
        (id) => new mongoose.Types.ObjectId(id)
      );
      matchConditions.push({
        subTypeId: { $in: subtypeObjectIds },
      });
    }

    // Exclude reported properties
    if (reportedIds.length > 0) {
      matchConditions.push({
        _id: { $nin: reportedIds.map((id) => new mongoose.Types.ObjectId(id)) },
      });
    }

    // Search text
    if (searchQuery && searchQuery.trim() !== "") {
      matchConditions.push({
        $or: [
          { title: { $regex: searchQuery, $options: "i" } },
          { description: { $regex: searchQuery, $options: "i" } },
        ],
      });
    }

    // Property type
    if (propertyType && propertyType.trim() !== "") {
      matchConditions.push({
        type: { $regex: `^${propertyType}$`, $options: "i" },
      });
    }

    // Add match stage
    if (matchConditions.length > 0) {
      pipeline.push({
        $match:
          matchConditions.length === 1
            ? matchConditions[0]
            : { $and: matchConditions },
      });
    }

    pipeline.push(
      {
        $lookup: {
          from: "property_types",
          localField: "typeId",
          foreignField: "_id",
          as: "typeInfo",
        },
      },
      {
        $unwind: {
          path: "$typeInfo",
          preserveNullAndEmptyArrays: true,
        },
      },
      {
        $addFields: {
          type: {
            $ifNull: ["$typeInfo.name", "N/A"],
          },
          subType: {
            $let: {
              vars: {
                matchedSub: {
                  $first: {
                    $filter: {
                      input: "$typeInfo.subtypes",
                      as: "sub",
                      cond: {
                        $eq: ["$$sub._id", "$subTypeId"],
                      },
                    },
                  },
                },
              },
              in: {
                $ifNull: ["$$matchedSub.name", "N/A"],
              },
            },
          },
        },
      }
    );

    // Projection
    pipeline.push({
      $project: {
        _id: 1,
        title: 1,
        description: 1,
        location: 1,
        images: 1,
        distance: "$dist.calculated",
      },
    });

    const results = await this.model.aggregate(pipeline);
    return results;
  }

  public getUniqueCities = async (country: string | null) => {
    let pipeline = [];

    if (country) {
      pipeline.push({
        $match: { "location.country": country },
      });
    }

    pipeline.push({
      $group: { _id: "$location.city" },
    });

    const cities = await this.model.aggregate(pipeline);

    return cities.map((city) => city._id);
  };

  public getFavouriteProperties = async (
    _ids: string[],
    userId?: string,
    ip?: string
  ) => {
    if (!_ids || !Array.isArray(_ids) || _ids.length === 0) {
      return [];
    }

    let reportedIds: string[] = [];
    if (userId || ip) {
      const reports = await PropertyReport.find(
        {
          ...(userId ? { userId } : {}),
          ...(ip ? { ip } : {}),
        },
        { propertyId: 1 }
      ).lean();

      reportedIds = reports.map((r) => r.propertyId.toString());
    }

    const matchConditions: any = {
      _id: { $in: _ids.map((id) => new mongoose.Types.ObjectId(id)) },
    };

    if (reportedIds.length > 0) {
      matchConditions._id.$nin = reportedIds.map(
        (id) => new mongoose.Types.ObjectId(id)
      );
    }

    const properties = await this.model.aggregate([
      { $match: matchConditions },
      {
        $project: {
          _id: 1,
          image: { $arrayElemAt: ["$images", 0] },
          title: 1,
          city: "$location.city",
        },
      },
    ]);

    return properties;
  };

  public changeStatusCronOperation = async () => {
    await this.model.updateMany(
      { expiresAt: { $lte: new Date() } },
      { $set: { status: false } }
    );
  };
}
