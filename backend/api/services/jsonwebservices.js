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
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
const tsyringe_1 = require("tsyringe");
let Jwt = class Jwt {
    constructor() {
        var _a, _b;
        this.accessTokenExpiry = "15m";
        this.refreshTokenExpiry = "86400m";
        if (!process.env.JWT_ACCESS_SECRET || !process.env.JWT_REFRESH_SECRET) {
            throw new Error("JWT secrets must be defined in environment variables");
        }
        this.accessSecret = (_a = process.env.JWT_ACCESS_SECRET) === null || _a === void 0 ? void 0 : _a.toString();
        this.refreshSecret = (_b = process.env.JWT_REFRESH_SECRET) === null || _b === void 0 ? void 0 : _b.toString();
    }
    generateAccessToken(payload) {
        const options = {
            expiresIn: 15 * 60,
            algorithm: "HS256",
        };
        return jsonwebtoken_1.default.sign(payload, this.accessSecret, options);
    }
    generateRefreshToken(payload) {
        const jti = crypto.randomUUID();
        const tokenPayload = { _id: payload._id, jti };
        const options = {
            expiresIn: 24 * 60 * 60,
            algorithm: "HS256",
        };
        return jsonwebtoken_1.default.sign(tokenPayload, this.refreshSecret, options);
    }
    verifyAccessToken(token) {
        try {
            const decoded = jsonwebtoken_1.default.verify(token, this.accessSecret, {
                algorithms: ["HS256"],
            });
            return { valid: true, expired: false, payload: decoded };
        }
        catch (error) {
            return {
                valid: false,
                expired: (error === null || error === void 0 ? void 0 : error.name) === "TokenExpiredError",
                error: error.message,
            };
        }
    }
    verifyRefreshToken(token) {
        try {
            const decoded = jsonwebtoken_1.default.verify(token, this.refreshSecret, {
                algorithms: ["HS256"],
            });
            return { valid: true, expired: false, payload: decoded };
        }
        catch (error) {
            return {
                valid: false,
                expired: (error === null || error === void 0 ? void 0 : error.name) === "TokenExpiredError",
                error: error.message,
            };
        }
    }
};
Jwt = __decorate([
    (0, tsyringe_1.injectable)(),
    __metadata("design:paramtypes", [])
], Jwt);
exports.default = Jwt;
