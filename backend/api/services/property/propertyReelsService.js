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
var __awaiter = (this && this.__awaiter) || function (thisArg, _arguments, P, generator) {
    function adopt(value) { return value instanceof P ? value : new P(function (resolve) { resolve(value); }); }
    return new (P || (P = Promise))(function (resolve, reject) {
        function fulfilled(value) { try { step(generator.next(value)); } catch (e) { reject(e); } }
        function rejected(value) { try { step(generator["throw"](value)); } catch (e) { reject(e); } }
        function step(result) { result.done ? resolve(result.value) : adopt(result.value).then(fulfilled, rejected); }
        step((generator = generator.apply(thisArg, _arguments || [])).next());
    });
};
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.PropertyReelsServices = void 0;
const tsyringe_1 = require("tsyringe");
const propertyService_1 = require("./propertyService");
const propertyComment_1 = require("../../models/propertyModels/propertyComment");
const transactionManager_1 = __importDefault(require("../../managers/transactionManager"));
const property_1 = require("../../models/propertyModels/property");
const mongoose_1 = require("mongoose");
const reactionType_1 = require("../../types/reactionType");
const commentReaction_1 = require("../../models/propertyModels/commentReaction");
const propertyReaction_1 = require("../../models/propertyModels/propertyReaction");
const tokenService_1 = require("../tokenService");
let PropertyReelsServices = class PropertyReelsServices extends propertyService_1.PropertyServices {
    constructor(transactionManager, tokenService) {
        super(transactionManager, tokenService);
        this.addComment = (propertyId, userId, text, parentId, _parentUserId) => __awaiter(this, void 0, void 0, function* () {
            return this.transactionManager.withTransaction(() => __awaiter(this, void 0, void 0, function* () {
                const session = this.transactionManager.session;
                let parentUserId = _parentUserId
                    ? new mongoose_1.Types.ObjectId(_parentUserId)
                    : null;
                const comment = new propertyComment_1.Comment({
                    propertyId,
                    userId,
                    text,
                    parentId: parentId || null,
                    parentUserId: parentUserId,
                });
                yield comment.save({ session });
                yield property_1.Property.findByIdAndUpdate(propertyId, { $inc: { commentCount: 1 } }, { session, new: true });
                const populatedComment = yield propertyComment_1.Comment.findById(comment._id)
                    .populate("user")
                    .populate("parentUser")
                    .session(session)
                    .lean({ virtuals: true });
                if (!populatedComment) {
                    throw new Error("Failed to retrieve newly created comment with population.");
                }
                return populatedComment;
            }));
        });
        this.getComments = (propertyId_1, ...args_1) => __awaiter(this, [propertyId_1, ...args_1], void 0, function* (propertyId, page = 1, userId) {
            const limit = 15;
            const skip = (page - 1) * limit;
            const propertyObjectId = new mongoose_1.Types.ObjectId(propertyId);
            const userObjectId = userId ? new mongoose_1.Types.ObjectId(userId) : null;
            // Count root comments
            const totalComment = yield propertyComment_1.Comment.countDocuments({
                propertyId: propertyObjectId,
                parentId: null,
            });
            const pipeline = [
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
            }
            else {
                pipeline.push({ $addFields: { userReaction: "NONE" } });
            }
            const rootComments = yield propertyComment_1.Comment.aggregate(pipeline);
            if (userObjectId) {
                for (const root of rootComments) {
                    if (!root.replies)
                        continue;
                    const replyIds = root.replies.map((r) => r._id);
                    if (!replyIds.length)
                        continue;
                    const replyReactions = yield commentReaction_1.CommentReaction.find({
                        userId: userObjectId,
                        commentId: { $in: replyIds },
                    })
                        .select("commentId reactionType")
                        .lean();
                    const reactionMap = {};
                    replyReactions.forEach((r) => (reactionMap[r.commentId.toString()] = r.reactionType));
                    root.replies = root.replies.map((r) => (Object.assign(Object.assign({}, r), { userReaction: reactionMap[r._id.toString()] || "NONE" })));
                }
            }
            else {
                rootComments.forEach((root) => {
                    if (!root.replies)
                        return;
                    root.replies = root.replies.map((r) => (Object.assign(Object.assign({}, r), { userReaction: "NONE" })));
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
        });
        this.addCommentReaction = (commentId, userId, newReactionType) => __awaiter(this, void 0, void 0, function* () {
            return this.transactionManager.withTransaction(() => __awaiter(this, void 0, void 0, function* () {
                const session = this.transactionManager.session;
                const commentObjectId = new mongoose_1.Types.ObjectId(commentId);
                const userObjectId = new mongoose_1.Types.ObjectId(userId);
                const existingReaction = yield commentReaction_1.CommentReaction.findOne({
                    userId: userObjectId,
                    commentId: commentObjectId,
                }).session(session);
                let commentUpdate = {};
                let updatedComment = null;
                let finalUserReaction = "NONE";
                if (!existingReaction) {
                    yield commentReaction_1.CommentReaction.create([
                        {
                            userId: userObjectId,
                            commentId: commentObjectId,
                            reactionType: newReactionType,
                        },
                    ], { session });
                    finalUserReaction = newReactionType;
                    const incrementField = newReactionType === reactionType_1.ReactionTypes.LIKE ? "likeCount" : "dislikeCount";
                    commentUpdate = { $inc: { [incrementField]: 1 } };
                }
                else if (existingReaction.reactionType === newReactionType) {
                    yield commentReaction_1.CommentReaction.deleteOne({ _id: existingReaction._id }, { session: session == undefined ? undefined : session });
                    finalUserReaction = "NONE";
                    const decrementField = newReactionType === reactionType_1.ReactionTypes.LIKE ? "likeCount" : "dislikeCount";
                    commentUpdate = { $inc: { [decrementField]: -1 } };
                }
                else {
                    const oldReactionType = existingReaction.reactionType;
                    yield commentReaction_1.CommentReaction.updateOne({ _id: existingReaction._id }, { $set: { reactionType: newReactionType } }, { session: session == undefined ? undefined : session });
                    finalUserReaction = newReactionType;
                    const decrementField = oldReactionType === reactionType_1.ReactionTypes.LIKE ? "likeCount" : "dislikeCount";
                    const incrementField = newReactionType === reactionType_1.ReactionTypes.LIKE ? "likeCount" : "dislikeCount";
                    commentUpdate = {
                        $inc: {
                            [decrementField]: -1,
                            [incrementField]: 1,
                        },
                    };
                }
                if (Object.keys(commentUpdate).length > 0) {
                    updatedComment = (yield propertyComment_1.Comment.findByIdAndUpdate(commentObjectId, commentUpdate, { new: true, session, select: "likeCount dislikeCount" }).lean());
                }
                else {
                    updatedComment = (yield propertyComment_1.Comment.findById(commentObjectId)
                        .select("likeCount dislikeCount")
                        .session(session)
                        .lean());
                }
                if (!updatedComment) {
                    throw new Error("Comment not found or update failed.");
                }
                return {
                    likeCount: updatedComment.likeCount || 0,
                    dislikeCount: updatedComment.dislikeCount || 0,
                    userReaction: finalUserReaction,
                };
            }));
        });
    }
    getReels(query, userId, ip) {
        return __awaiter(this, void 0, void 0, function* () {
            const { limit = 15, page = 1, search, country } = query;
            const userObjectId = userId ? new mongoose_1.Types.ObjectId(userId) : null;
            const filters = {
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
            if (country)
                filters["location.country"] = new RegExp(country, "i");
            if (search) {
                filters["$or"] = [
                    { title: { $regex: search, $options: "i" } },
                    { description: { $regex: search, $options: "i" } },
                ];
            }
            const reactionLookupPipeline = userObjectId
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
            const reportFilterPipeline = userId || ip
                ? [
                    {
                        $lookup: {
                            from: "property_reports",
                            let: { propertyId: "$_id" },
                            pipeline: [
                                {
                                    $match: Object.assign(Object.assign({ $expr: { $eq: ["$propertyId", "$$propertyId"] } }, (userId ? { userId: userObjectId } : {})), (ip ? { ip } : {})),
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
            const properties = yield this.model.aggregate([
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
            const total = yield this.model.countDocuments(filters);
            return {
                data: properties,
                pagination: {
                    page,
                    limit,
                    totalPages: Math.ceil(total / limit),
                    total,
                },
            };
        });
    }
    addReactionToProperty(propertyId, userId, reactionType) {
        return __awaiter(this, void 0, void 0, function* () {
            return this.transactionManager.withTransaction(() => __awaiter(this, void 0, void 0, function* () {
                const session = this.transactionManager.session;
                const previousReaction = yield propertyReaction_1.PropertyReaction.findOne({ userId, propertyId }, "reactionType").session(session);
                const isRemoval = previousReaction && previousReaction.reactionType === reactionType;
                const propertyUpdate = { $inc: {} };
                let finalUserReaction = reactionType_1.ReactionTypes.NONE;
                if (previousReaction) {
                    if (previousReaction.reactionType === reactionType_1.ReactionTypes.LIKE) {
                        propertyUpdate.$inc.likeCount = -1;
                    }
                    else if (previousReaction.reactionType === reactionType_1.ReactionTypes.DISLIKE) {
                        propertyUpdate.$inc.dislikeCount = -1;
                    }
                }
                if (isRemoval) {
                    yield propertyReaction_1.PropertyReaction.deleteOne({ userId, propertyId }, { session: session == undefined ? undefined : session });
                    finalUserReaction = reactionType_1.ReactionTypes.NONE;
                }
                else {
                    const filter = { userId, propertyId };
                    const update = { $set: { reactionType } };
                    const options = {
                        new: true,
                        upsert: true,
                        setDefaultsOnInsert: true,
                        session,
                    };
                    yield propertyReaction_1.PropertyReaction.findOneAndUpdate(filter, update, options);
                    finalUserReaction = reactionType;
                    if (reactionType === reactionType_1.ReactionTypes.LIKE) {
                        propertyUpdate.$inc.likeCount =
                            (propertyUpdate.$inc.likeCount || 0) + 1;
                    }
                    else if (reactionType === reactionType_1.ReactionTypes.DISLIKE) {
                        propertyUpdate.$inc.dislikeCount =
                            (propertyUpdate.$inc.dislikeCount || 0) + 1;
                    }
                }
                const hasNetChange = Object.keys(propertyUpdate.$inc).length > 0;
                let finalProperty;
                if (hasNetChange) {
                    finalProperty = yield property_1.Property.findByIdAndUpdate(propertyId, propertyUpdate, {
                        new: true,
                        select: "likeCount dislikeCount",
                        session,
                    }).lean();
                }
                else {
                    finalProperty = yield property_1.Property.findById(propertyId)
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
            }));
        });
    }
};
exports.PropertyReelsServices = PropertyReelsServices;
exports.PropertyReelsServices = PropertyReelsServices = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [transactionManager_1.default,
        tokenService_1.TokenServices])
], PropertyReelsServices);
