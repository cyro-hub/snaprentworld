"use strict";
var __decorate = (this && this.__decorate) || function (decorators, target, key, desc) {
    var c = arguments.length, r = c < 3 ? target : desc === null ? desc = Object.getOwnPropertyDescriptor(target, key) : desc, d;
    if (typeof Reflect === "object" && typeof Reflect.decorate === "function") r = Reflect.decorate(decorators, target, key, desc);
    else for (var i = decorators.length - 1; i >= 0; i--) if (d = decorators[i]) r = (c < 3 ? d(r) : c > 3 ? d(target, key, r) : d(target, key)) || r;
    return c > 3 && r && Object.defineProperty(target, key, r), r;
};
Object.defineProperty(exports, "__esModule", { value: true });
const tsyringe_1 = require("tsyringe");
let ResponseManager = class ResponseManager {
    constructor() {
        this.body = null;
    }
    success(message, data, meta) {
        this.body = { success: true, message, data, meta };
        return this;
    }
    error(message, errors, meta) {
        this.body = { success: false, message, errors, meta };
        return this;
    }
    auth(message, tokens, user) {
        this.body = { success: true, message, data: { tokens, user } };
        return this;
    }
    send(res, statusCode = 200) {
        return res.status(statusCode).json(this.body);
    }
};
ResponseManager = __decorate([
    (0, tsyringe_1.injectable)()
], ResponseManager);
exports.default = ResponseManager;
