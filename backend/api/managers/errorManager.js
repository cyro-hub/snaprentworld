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
const mongodb_1 = require("mongodb");
const responseManager_1 = __importDefault(require("./responseManager"));
const error_1 = __importDefault(require("../models/utils/error"));
const logger_1 = require("../config/logger");
let ErrorManager = class ErrorManager {
    constructor(responseManager) {
        this.responseManager = responseManager;
    }
    handleDuplicate(error) {
        const errorMessage = error.errmsg;
        const collectionRegex = /collection: (\S+)/;
        const match = errorMessage.match(collectionRegex);
        if (match && match[1]) {
            if (match[1].split(".")[1] === "users") {
                return this.responseManager.error("Invalid user credentials.");
            }
            else {
                const key = Object.keys(error.keyValue)[0];
                const value = error.keyValue[key];
                return this.responseManager.error(`${value} already exists in ${match[1].split(".")[1]}`);
            }
        }
        return this.responseManager.error("Collection name not found in error message.");
    }
    handleCustomError(error) {
        var _a, _b;
        const { validationError } = error.details;
        const message = ((_b = (_a = validationError === null || validationError === void 0 ? void 0 : validationError[0]) === null || _a === void 0 ? void 0 : _a.messages) === null || _b === void 0 ? void 0 : _b[0]) || "Check all input fields";
        return this.responseManager.error(message);
    }
    handleOtherError(error) {
        return this.responseManager.error(error.message);
    }
    handler(fn) {
        return (req, res, next) => __awaiter(this, void 0, void 0, function* () {
            try {
                yield fn(req, res, next);
            }
            catch (error) {
                // console.log(error);
                // Handle invalid ObjectId
                if (error.name === "CastError") {
                    return this.responseManager.error("Invalid ID format").send(res, 400);
                }
                // Handle Mongo duplicate key
                if (error instanceof mongodb_1.MongoServerError && error.code === 11000) {
                    return this.handleDuplicate(error).send(res, 409);
                }
                // Handle custom validation errors
                if (error instanceof error_1.default) {
                    const { statusCode } = error.details;
                    return this.handleCustomError(error).send(res, statusCode);
                }
                // Generic JS Error
                if (error instanceof Error) {
                    return this.handleOtherError(error).send(res, 500);
                }
                // Fallback
                logger_1.logger.error(error);
                return this.responseManager
                    .error("Internal server error.")
                    .send(res, 500);
            }
        });
    }
};
ErrorManager = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [responseManager_1.default])
], ErrorManager);
exports.default = ErrorManager;
