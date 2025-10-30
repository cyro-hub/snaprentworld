import { injectable } from "tsyringe";
import { Services } from "../services";
import {
  PropertyRating,
  PropertyRatingDocument,
} from "../../models/propertyModels/propertyRating";
import { PipelineStage } from "mongoose";
import { Property } from "../../models/propertyModels/property";

@injectable()
export class PropertyRatingServices extends Services<PropertyRatingDocument> {
  constructor() {
    super(PropertyRating);
  }

  public addPropertyRating = async (
    { stars, comment }: { stars: number; comment?: string },
    _id: string,
    userId: string
  ) => {
    const propertyId = this.validateObjectId(_id);

    const property = await Property.findById(propertyId, {
      _id: 1,
      commentCount: 1,
    });
    if (!property) {
      throw new Error("Property not found");
    }

    const userObjectId = this.validateObjectId(userId);

    const rating = await PropertyRating.findOneAndUpdate(
      { propertyId, userId: userObjectId },
      {
        $set: {
          stars,
          comment,
          createdAt: new Date(),
        },
      },
      { upsert: true, new: true }
    );

    const stats = await PropertyRating.aggregate([
      { $match: { propertyId } },
      { $group: { _id: "$propertyId", avgStars: { $avg: "$stars" } } },
    ]);

    let avgRating = stats.length > 0 ? stats[0].avgStars : 0;
    avgRating = Math.round(avgRating * 2) / 2;

    await Property.updateOne(
      { _id: propertyId },
      {
        $set: { averageRating: avgRating },
      }
    );

    return rating;
  };

  public getReviewsAndRating = async (
    _id: string,
    page: number = 1,
    limit: number = 3
  ) => {
    const propertyId = this.validateObjectId(_id);
    const skip = (page - 1) * limit;

    const pipeline: PipelineStage[] = [
      { $match: { propertyId } } as PipelineStage,
      {
        $lookup: {
          from: "users",
          localField: "userId",
          foreignField: "_id",
          as: "user",
        },
      } as PipelineStage,
      {
        $unwind: { path: "$user", preserveNullAndEmptyArrays: true },
      } as PipelineStage,
      {
        $addFields: {
          user: {
            fullName: { $ifNull: ["$user.fullName", "Anonymous"] },
            image: { $ifNull: ["$user.image", null] },
          },
        },
      } as PipelineStage,
      { $sort: { createdAt: -1 } } as PipelineStage,
      {
        $facet: {
          reviews: [{ $skip: skip }, { $limit: limit }],
          totalCount: [{ $count: "count" }],
        },
      } as PipelineStage,
    ];

    const result = await PropertyRating.aggregate(pipeline);

    const reviews = result[0]?.reviews || [];
    const totalReviews = result[0]?.totalCount[0]?.count || 0;

    const property = await Property.findById(propertyId, {
      averageRating: 1,
      viewCount: 1,
    }).lean();

    if (!property) throw new Error("Property not found");

    const formattedReviews = reviews.map((review: any) => ({
      _id: review._id,
      stars: review.stars,
      comment: review.comment,
      createdAt: review.createdAt,
      user: {
        fullName: this.maskName(review.user.fullName),
        image: review.user.image,
      },
    }));

    return {
      pagination: {
        averageRating: property.averageRating ?? 0,
        viewCount: property.viewCount ?? 0,
        totalReviews,
        page,
        limit,
        totalPages: Math.ceil(totalReviews / limit),
      },
      reviews: formattedReviews,
    };
  };
}
