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
const userService_1 = require("../services/userService");
const responseManager_1 = __importDefault(require("../managers/responseManager"));
const errorManager_1 = __importDefault(require("../managers/errorManager"));
let UserController = class UserController {
    constructor(asyncHandler, userService, responseManager) {
        this.asyncHandler = asyncHandler;
        this.userService = userService;
        this.responseManager = responseManager;
        this.getUser = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const user = yield this.userService.getUser(userId);
            return this.responseManager
                .success("user fetched successfully", user)
                .send(res, 200);
        }));
        this.updateUser = this.asyncHandler.handler((req, res, next) => __awaiter(this, void 0, void 0, function* () {
            var _a;
            const userId = (_a = req.user) === null || _a === void 0 ? void 0 : _a._id;
            const updatedUser = yield this.userService.updateUser(userId, req.body);
            return this.responseManager
                .success("Updated user fetched successfully", updatedUser)
                .send(res, 200);
        }));
    }
};
UserController = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [errorManager_1.default,
        userService_1.UserServices,
        responseManager_1.default])
], UserController);
exports.default = UserController;
