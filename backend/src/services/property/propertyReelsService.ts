import { injectable } from "tsyringe";
import { PropertyServices } from "./propertyService";
import {
  CommentDocument,
  Comment,
  PopulatedComment,
  ClientComment,
} from "../../models/property/propertyComment";
import TransactionManager from "../../managers/transactionManager";
import { Property } from "../../models/property/property";
import { Types } from "mongoose";
import { ReactionType, ReactionTypes } from "../../types/reactionType";
import { CommentReaction } from "../../models/property/commentReaction";
import { PropertyReaction } from "../../models/property/propertyReaction";
import { TokenServices } from "../tokenService";
import { LocationServices } from "../locationService";

@injectable()
export class PropertyReelsServices extends PropertyServices {
  constructor(
    transactionManager: TransactionManager,
    locationService: LocationServices,
    tokenService: TokenServices
  ) {
    super(transactionManager, locationService);
  }

  async getReels(
    query: {
      page?: number;
      limit?: number;
      search?: string;
      country?: string;
    },
    userId?: any,
    ip?: any
  ) {
    const { limit = 15, page = 1, search, country } = query;

    const userObjectId = userId ? new Types.ObjectId(userId) : null;

    const filters: any = {
      status: true,
      $and: [
        {
          $and: [
            { videos: { $exists: true } },
            { videos: { $ne: [] } },
            { videos: { $ne: null } },
          ],
        },
        {
          $and: [
            { images: { $exists: true } },
            { images: { $ne: [] } },
            { images: { $ne: null } },
          ],
        },
      ],
    };

    if (country) filters["location.country"] = new RegExp(country, "i");

    if (search) {
      filters["$or"] = [
        { title: { $regex: search, $options: "i" } },
        { description: { $regex: search, $options: "i" } },
      ];
    }

    const reactionLookupPipeline: any[] = userObjectId
      ? [
          {
            $lookup: {
              from: "property_reactions",
              let: { propertyId: "$_id" },
              pipeline: [
                {
                  $match: {
                    $expr: {
                      $and: [
                        { $eq: ["$propertyId", "$$propertyId"] },
                        { $eq: ["$userId", userObjectId] },
                      ],
                    },
                  },
                },
                { $project: { _id: 0, reactionType: 1 } },
              ],
              as: "userReactionDoc",
            },
          },
          {
            $addFields: {
              userReaction: {
                $ifNull: [
                  { $arrayElemAt: ["$userReactionDoc.reactionType", 0] },
                  "NONE",
                ],
              },
            },
          },
          { $unset: "userReactionDoc" },
        ]
      : [{ $addFields: { userReaction: "NONE" } }];

    const reportFilterPipeline: any[] =
      userId || ip
        ? [
            {
              $lookup: {
                from: "property_reports",
                let: { propertyId: "$_id" },
                pipeline: [
                  {
                    $match: {
                      $expr: { $eq: ["$propertyId", "$$propertyId"] },
                      ...(userId ? { userId: userObjectId } : {}),
                      ...(ip ? { ip } : {}),
                    },
                  },
                  { $project: { _id: 1 } },
                ],
                as: "reports",
              },
            },
            { $match: { reports: { $size: 0 } } }, // exclude reported
            { $unset: "reports" },
          ]
        : [];

    const properties = await this.model.aggregate([
      { $match: filters },
      ...reportFilterPipeline,
      ...reactionLookupPipeline,
      { $sort: { createdAt: -1 } },
      { $skip: (page - 1) * limit },
      { $limit: limit },
      {
        $addFields: {
          videoUrl: { $arrayElemAt: ["$videos", 0] },
          thumbnailUrl: { $arrayElemAt: ["$images", 0] },
        },
      },
      {
        $project: {
          _id: 1,
          videoUrl: 1,
          thumbnailUrl: 1,
          title: 1,
          description: 1,
          paymentFrequency: 1,
          rentAmount: 1,
          currency: 1,
          size: 1,
          likeCount: 1,
          dislikeCount: 1,
          averageRating: 1,
          viewCount: 1,
          commentCount: 1,
          userReaction: 1,
        },
      },
    ]);

    const total = await this.model.countDocuments(filters);

    return {
      data: properties,
      pagination: {
        page,
        limit,
        totalPages: Math.ceil(total / limit),
        total,
      },
    };
  }

  addComment = async (
    propertyId: string,
    userId: string,
    text: string,
    parentId?: string,
    _parentUserId?: string
  ): Promise<PopulatedComment> => {
    return this.transactionManager.withTransaction(async () => {
      const session = this.transactionManager.session;

      let parentUserId: Types.ObjectId | null = _parentUserId
        ? new Types.ObjectId(_parentUserId)
        : null;

      const comment = new Comment({
        propertyId,
        userId,
        text,
        parentId: parentId || null,
        parentUserId: parentUserId,
      });

      await comment.save({ session });

      await Property.findByIdAndUpdate(
        propertyId,
        { $inc: { commentCount: 1 } },
        { session, new: true }
      );

      const populatedComment = await Comment.findById(comment._id)
        .populate("user")
        .populate("parentUser")
        .session(session)
        .lean({ virtuals: true });

      if (!populatedComment) {
        throw new Error(
          "Failed to retrieve newly created comment with population."
        );
      }

      return populatedComment as any;
    });
  };

  getComments = async (
    propertyId: string,
    page: number = 1,
    userId?: string | Types.ObjectId
  ): Promise<{ pagination: any; comments: ClientComment[] }> => {
    const limit = 15;
    const skip = (page - 1) * limit;

    const propertyObjectId = new Types.ObjectId(propertyId);
    const userObjectId = userId ? new Types.ObjectId(userId) : null;

    // Count root comments
    const totalComment = await Comment.countDocuments({
      propertyId: propertyObjectId,
      parentId: null,
    });

    const pipeline: any[] = [
      {
        $match: {
          propertyId: propertyObjectId,
          parentId: null,
        },
      },
      {
        $sort: {
          createdAt: -1,
        },
      },
      {
        $skip: 0,
      },
      {
        $limit: 15,
      },
      {
        $lookup: {
          from: "users",
          localField: "userId",
          foreignField: "_id",
          as: "user",
        },
      },
      {
        $unwind: {
          path: "$user",
          preserveNullAndEmptyArrays: true,
        },
      },
      {
        $lookup: {
          from: "comments",
          let: {
            rootId: "$_id",
          },
          pipeline: [
            {
              $match: {
                $expr: {
                  $eq: ["$parentId", "$$rootId"],
                },
              },
            },
            {
              $sort: {
                createdAt: 1,
              },
            },
            {
              $lookup: {
                from: "users",
                localField: "userId",
                foreignField: "_id",
                as: "user",
              },
            },
            {
              $unwind: {
                path: "$user",
                preserveNullAndEmptyArrays: true,
              },
            },
            {
              $addFields: {
                user: {
                  fullName: "$user.fullName",
                  image: "$user.image",
                },
              },
            },
            {
              $lookup: {
                from: "users",
                localField: "parentUserId",
                foreignField: "_id",
                as: "parentUser",
              },
            },
            {
              $unwind: {
                path: "$parentUser",
                preserveNullAndEmptyArrays: true,
              },
            },
            {
              $addFields: {
                parentUser: {
                  fullName: "$parentUser.fullName",
                },
              },
            },
            {
              $project: {
                _id: 1,
                propertyId: 1,
                userId: 1,
                text: 1,
                parentId: 1,
                parentUserId: 1,
                likeCount: 1,
                dislikeCount: 1,
                createdAt: 1,
                updatedAt: 1,
                __v: 1,
                user: {
                  _id: "$user._id",
                  fullName: "$user.fullName",
                  image: "$user.image",
                },
                parentUser: {
                  _id: "$parentUser._id",
                  fullName: "$parentUser.fullName",
                  image: "$parentUser.image",
                },
                replies: 1,
              },
            },
          ],
          as: "replies",
        },
      },
      {
        $project: {
          _id: 1,
          propertyId: 1,
          userId: 1,
          text: 1,
          parentId: 1,
          parentUserId: 1,
          likeCount: 1,
          dislikeCount: 1,
          createdAt: 1,
          updatedAt: 1,
          __v: 1,
          user: {
            _id: "$user._id",
            fullName: "$user.fullName",
            image: "$user.image",
          },
          replies: 1,
        },
      },
    ];

    // Root reactions
    if (userObjectId) {
      pipeline.push({
        $lookup: {
          from: "comment_reactions",
          let: { commentId: "$_id" },
          pipeline: [
            {
              $match: {
                $expr: {
                  $and: [
                    { $eq: ["$commentId", "$$commentId"] },
                    { $eq: ["$userId", userObjectId] },
                  ],
                },
              },
            },
            { $project: { reactionType: 1 } },
          ],
          as: "userReaction",
        },
      });
      pipeline.push({
        $addFields: {
          userReaction: {
            $ifNull: [
              { $arrayElemAt: ["$userReaction.reactionType", 0] },
              "NONE",
            ],
          },
        },
      });
    } else {
      pipeline.push({ $addFields: { userReaction: "NONE" } });
    }

    const rootComments = await Comment.aggregate(pipeline);

    if (userObjectId) {
      for (const root of rootComments) {
        if (!root.replies) continue;
        const replyIds = root.replies.map((r: any) => r._id);
        if (!replyIds.length) continue;

        const replyReactions = await CommentReaction.find({
          userId: userObjectId,
          commentId: { $in: replyIds },
        })
          .select("commentId reactionType")
          .lean();

        const reactionMap: Record<string, string> = {};
        replyReactions.forEach(
          (r) => (reactionMap[r.commentId.toString()] = r.reactionType)
        );

        root.replies = root.replies.map((r: any) => ({
          ...r,
          userReaction: reactionMap[r._id.toString()] || "NONE",
        }));
      }
    } else {
      rootComments.forEach((root) => {
        if (!root.replies) return;
        root.replies = root.replies.map((r: any) => ({
          ...r,
          userReaction: "NONE",
        }));
      });
    }

    return {
      pagination: {
        totalComment,
        page,
        limit,
        totalPages: Math.ceil(totalComment / limit),
      },
      comments: rootComments,
    };
  };

  addCommentReaction = async (
    commentId: string | Types.ObjectId,
    userId: string | Types.ObjectId,
    newReactionType: ReactionType
  ): Promise<{
    likeCount: number;
    dislikeCount: number;
    userReaction: ReactionType | "NONE";
  }> => {
    return this.transactionManager.withTransaction(async () => {
      const session = this.transactionManager.session;

      const commentObjectId = new Types.ObjectId(commentId);
      const userObjectId = new Types.ObjectId(userId);

      const existingReaction = await CommentReaction.findOne({
        userId: userObjectId,
        commentId: commentObjectId,
      }).session(session);

      let commentUpdate: any = {};
      let updatedComment: CommentDocument | null = null;

      let finalUserReaction: ReactionType | "NONE" = "NONE";

      if (!existingReaction) {
        await CommentReaction.create(
          [
            {
              userId: userObjectId,
              commentId: commentObjectId,
              reactionType: newReactionType,
            },
          ],
          { session }
        );

        finalUserReaction = newReactionType;

        const incrementField =
          newReactionType === ReactionTypes.LIKE ? "likeCount" : "dislikeCount";
        commentUpdate = { $inc: { [incrementField]: 1 } };
      } else if (existingReaction.reactionType === newReactionType) {
        await CommentReaction.deleteOne(
          { _id: existingReaction._id },
          { session: session == undefined ? undefined : session }
        );

        finalUserReaction = "NONE";

        const decrementField =
          newReactionType === ReactionTypes.LIKE ? "likeCount" : "dislikeCount";
        commentUpdate = { $inc: { [decrementField]: -1 } };
      } else {
        const oldReactionType = existingReaction.reactionType;

        await CommentReaction.updateOne(
          { _id: existingReaction._id },
          { $set: { reactionType: newReactionType } },
          { session: session == undefined ? undefined : session }
        );

        finalUserReaction = newReactionType;

        const decrementField =
          oldReactionType === ReactionTypes.LIKE ? "likeCount" : "dislikeCount";
        const incrementField =
          newReactionType === ReactionTypes.LIKE ? "likeCount" : "dislikeCount";

        commentUpdate = {
          $inc: {
            [decrementField]: -1,
            [incrementField]: 1,
          },
        };
      }

      if (Object.keys(commentUpdate).length > 0) {
        updatedComment = (await Comment.findByIdAndUpdate(
          commentObjectId,
          commentUpdate,
          { new: true, session, select: "likeCount dislikeCount" }
        ).lean()) as CommentDocument;
      } else {
        updatedComment = (await Comment.findById(commentObjectId)
          .select("likeCount dislikeCount")
          .session(session)
          .lean()) as CommentDocument;
      }

      if (!updatedComment) {
        throw new Error("Comment not found or update failed.");
      }

      return {
        likeCount: updatedComment.likeCount || 0,
        dislikeCount: updatedComment.dislikeCount || 0,
        userReaction: finalUserReaction,
      };
    });
  };

  public async addReactionToProperty(
    propertyId: string | Types.ObjectId,
    userId: Types.ObjectId,
    reactionType: ReactionType
  ): Promise<{
    likeCount: number;
    dislikeCount: number;
    userReaction: ReactionType;
  }> {
    return this.transactionManager.withTransaction(async () => {
      const session = this.transactionManager.session;

      const previousReaction = await PropertyReaction.findOne(
        { userId, propertyId },
        "reactionType"
      ).session(session);

      const isRemoval =
        previousReaction && previousReaction.reactionType === reactionType;

      const propertyUpdate: {
        $inc: { likeCount?: number; dislikeCount?: number };
      } = { $inc: {} };

      let finalUserReaction: ReactionType = ReactionTypes.NONE;

      if (previousReaction) {
        if (previousReaction.reactionType === ReactionTypes.LIKE) {
          propertyUpdate.$inc.likeCount = -1;
        } else if (previousReaction.reactionType === ReactionTypes.DISLIKE) {
          propertyUpdate.$inc.dislikeCount = -1;
        }
      }

      if (isRemoval) {
        await PropertyReaction.deleteOne(
          { userId, propertyId },
          { session: session == undefined ? undefined : session }
        );
        finalUserReaction = ReactionTypes.NONE;
      } else {
        const filter = { userId, propertyId };
        const update = { $set: { reactionType } };
        const options = {
          new: true,
          upsert: true,
          setDefaultsOnInsert: true,
          session,
        };

        await PropertyReaction.findOneAndUpdate(filter, update, options);

        finalUserReaction = reactionType;

        if (reactionType === ReactionTypes.LIKE) {
          propertyUpdate.$inc.likeCount =
            (propertyUpdate.$inc.likeCount || 0) + 1;
        } else if (reactionType === ReactionTypes.DISLIKE) {
          propertyUpdate.$inc.dislikeCount =
            (propertyUpdate.$inc.dislikeCount || 0) + 1;
        }
      }

      const hasNetChange = Object.keys(propertyUpdate.$inc).length > 0;
      let finalProperty;

      if (hasNetChange) {
        finalProperty = await Property.findByIdAndUpdate(
          propertyId,
          propertyUpdate,
          {
            new: true,
            select: "likeCount dislikeCount",
            session,
          }
        ).lean();
      } else {
        finalProperty = await Property.findById(propertyId)
          .select("likeCount dislikeCount")
          .session(session)
          .lean();
      }

      if (!finalProperty) {
        throw new Error("Property not found after reaction update.");
      }

      return {
        likeCount: finalProperty.likeCount || 0,
        dislikeCount: finalProperty.dislikeCount || 0,
        userReaction: finalUserReaction, // 👈 ADDED to response
      };
    });
  }
}
