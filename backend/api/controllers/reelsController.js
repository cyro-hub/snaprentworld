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
const tsyringe_1 = require("tsyringe");
const responseManager_1 = __importDefault(require("../managers/responseManager"));
const propertyReelsService_1 = require("../services/property/propertyReelsService");
const errorManager_1 = __importDefault(require("../managers/errorManager"));
let ReelsController = class ReelsController {
    constructor(asyncHandler, propertyReelsService, responseManager) {
        this.asyncHandler = asyncHandler;
        this.propertyReelsService = propertyReelsService;
        this.responseManager = responseManager;
        this.getReels = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const limit = Number(req.query.limit) || 10;
            const page = Number(req.query.page) || 1;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const ip = req === null || req === void 0 ? void 0 : req.ip;
            const query = Object.assign(Object.assign({}, req.query), { limit: limit, page: page });
            const results = yield this.propertyReelsService.getReels(query, userId, ip);
            return this.responseManager
                .success("Properties fetched successfully", results === null || results === void 0 ? void 0 : results.data, results === null || results === void 0 ? void 0 : results.pagination)
                .send(res);
        }));
        this.addComment = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const { _id } = req.params;
            const { text, parentId, parentUserId } = req.body;
            if (!text) {
                return this.responseManager.error("Comment is required").send(res, 400);
            }
            const review = yield this.propertyReelsService.addComment(_id, userId, text, parentId, parentUserId);
            return this.responseManager
                .success("Your comment has been submitted.", review)
                .send(res);
        }));
        this.getComments = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const { _id } = req.params;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const page = req.query.page ? Number(req.query.page) : undefined;
            const result = yield this.propertyReelsService.getComments(_id, page, userId);
            return this.responseManager
                .success("Successful.", result.comments, result.pagination)
                .send(res);
        }));
        this.addCommentReaction = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const { _commentId } = req.params;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const { reactionType } = req.body;
            const page = req.query.page ? Number(req.query.page) : undefined;
            const result = yield this.propertyReelsService.addCommentReaction(_commentId, userId, reactionType);
            return this.responseManager.success("Successful.", result).send(res);
        }));
        this.addReactionToProperty = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const { _propertyId } = req.params;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const { reactionType } = req.body;
            const page = req.query.page ? Number(req.query.page) : undefined;
            const result = yield this.propertyReelsService.addReactionToProperty(_propertyId, userId, reactionType);
            return this.responseManager.success("Successful.", result).send(res);
        }));
    }
};
ReelsController = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [errorManager_1.default,
        propertyReelsService_1.PropertyReelsServices,
        responseManager_1.default])
], ReelsController);
exports.default = ReelsController;
