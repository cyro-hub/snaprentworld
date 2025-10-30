"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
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
const mongoose_1 = __importDefault(require("mongoose"));
const tsyringe_1 = require("tsyringe");
const error_1 = __importDefault(require("../models/utils/error"));
let TransactionManager = class TransactionManager {
    constructor() {
        this.session = null;
    }
    createAndStartTransaction() {
        return __awaiter(this, void 0, void 0, function* () {
            try {
                this.session = yield mongoose_1.default.startSession();
                yield this.session.startTransaction();
            }
            catch (error) {
                throw new error_1.default("Error starting transaction.", { statusCode: 500 });
            }
        });
    }
    abortTransaction() {
        return __awaiter(this, void 0, void 0, function* () {
            if (this.session) {
                try {
                    yield this.session.abortTransaction();
                    this.session = null;
                }
                catch (error) {
                    throw new error_1.default("Error aborting transaction.", {
                        statusCode: 500,
                    });
                }
            }
        });
    }
    commitTransaction() {
        return __awaiter(this, void 0, void 0, function* () {
            if (this.session) {
                try {
                    yield this.session.commitTransaction();
                    this.session = null;
                }
                catch (error) {
                    throw new error_1.default("Error committing transaction.", {
                        statusCode: 500,
                    });
                }
            }
        });
    }
    withTransaction(callback) {
        return __awaiter(this, void 0, void 0, function* () {
            try {
                yield this.createAndStartTransaction();
                const result = yield callback();
                yield this.commitTransaction();
                return result;
            }
            catch (error) {
                yield this.abortTransaction();
                throw error;
            }
        });
    }
};
TransactionManager = __decorate([
    (0, tsyringe_1.injectable)()
], TransactionManager);
exports.default = TransactionManager;
