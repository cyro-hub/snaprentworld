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
Object.defineProperty(exports, "__esModule", { value: true });
exports.UserServices = void 0;
const tsyringe_1 = require("tsyringe");
const services_1 = require("./services");
const user_1 = require("../models/user");
let UserServices = class UserServices extends services_1.Services {
    constructor() {
        super(user_1.User);
        this.getUser = (userId) => __awaiter(this, void 0, void 0, function* () {
            this.validateObjectId(userId);
            const user = yield this.model
                .findById(userId)
                .select("email fullName image phone provider");
            if (!user) {
                throw new Error("User not found");
            }
            return user;
        });
        this.updateUser = (userId, updateData) => __awaiter(this, void 0, void 0, function* () {
            this.validateObjectId(userId);
            const updatedUser = yield this.model
                .findByIdAndUpdate(userId, { $set: updateData }, { new: true, runValidators: true } // new: true returns updated doc
            )
                .select("email fullName image phone provider");
            if (!updatedUser) {
                throw new Error("User not found");
            }
            return updatedUser;
        });
        this.deleteUser = (userId) => __awaiter(this, void 0, void 0, function* () {
            this.validateObjectId(userId);
            const deletedUser = yield user_1.User.findByIdAndDelete(userId).select("-password -tokenPackages");
            if (!deletedUser) {
                throw new Error("User not found");
            }
            return deletedUser;
        });
        this.getAllUsers = (...args_1) => __awaiter(this, [...args_1], void 0, function* (page = 1, limit = 10) {
            const skip = (page - 1) * limit;
            const users = yield user_1.User.find()
                .select("-password -tokenPackages")
                .skip(skip)
                .limit(limit);
            const total = yield user_1.User.countDocuments();
            return {
                users,
                total,
                page,
                totalPages: Math.ceil(total / limit),
            };
        });
        this.changeUserStatus = (userId, isActive) => __awaiter(this, void 0, void 0, function* () {
            this.validateObjectId(userId);
            const updatedUser = yield user_1.User.findByIdAndUpdate(userId, { $set: { isActive } }, { new: true, runValidators: true }).select("-password -tokenPackages");
            if (!updatedUser) {
                throw new Error("User not found");
            }
            return updatedUser;
        });
    }
};
exports.UserServices = UserServices;
exports.UserServices = UserServices = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [])
], UserServices);
