"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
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
exports.Services = void 0;
const tsyringe_1 = require("tsyringe");
const mongoose_1 = __importStar(require("mongoose"));
const error_1 = __importDefault(require("../models/utils/error"));
const class_transformer_1 = require("class-transformer");
const class_validator_1 = require("class-validator");
let Services = class Services {
    constructor(model) {
        this.message = "No message provided.";
        this.data = {};
        this.createDoc = (args) => __awaiter(this, void 0, void 0, function* () {
            const newDoc = new this.model(args);
            yield newDoc.save();
            return newDoc;
        });
        this.getDoc = (args) => __awaiter(this, void 0, void 0, function* () {
            const doc = yield this.model.findOne(args);
            if (!doc) {
                throw new error_1.default(`${this.getModelName()} not found.`, {
                    statusCode: 404,
                });
            }
            return doc;
        });
        this.getDocs = (args) => __awaiter(this, void 0, void 0, function* () {
            const docs = yield this.model.find(args);
            return docs;
        });
        this.validateInput = (dtoClass, args) => __awaiter(this, void 0, void 0, function* () {
            const createDto = (0, class_transformer_1.plainToInstance)(dtoClass, args);
            const errors = yield (0, class_validator_1.validate)(createDto);
            if (errors.length > 0) {
                const validationErrors = errors.map((error) => ({
                    field: error.property,
                    messages: Object.values(error.constraints || {}),
                }));
                throw new error_1.default("Validation failed.", {
                    statusCode: 400,
                    validationError: validationErrors,
                });
            }
            return;
        });
        this.validateObjectId = (id) => {
            if (!mongoose_1.default.Types.ObjectId.isValid(id)) {
                throw new error_1.default(`Invalid ID.`, {
                    statusCode: 400,
                });
            }
            return new mongoose_1.Types.ObjectId(id);
        };
        this.model = model;
    }
    maskName(fullName) {
        if (!fullName)
            return "Anonymous";
        const parts = fullName.split(" ");
        return parts
            .map((part) => {
            if (part.length <= 2)
                return part[0] + "*"; // very short names
            const visible = part.slice(0, 2); // first 2 chars visible
            const hidden = "*".repeat(Math.max(part.length - 2, 1));
            return visible + hidden;
        })
            .join(" ");
    }
    getModelName() {
        return this.model.modelName;
    }
};
exports.Services = Services;
exports.Services = Services = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [mongoose_1.Model])
], Services);
