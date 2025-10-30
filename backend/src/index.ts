import "reflect-metadata";
import App from "./app";
import { container } from "tsyringe";
import CronManager from "./managers/cronManager";
import dotenv from "dotenv";
dotenv.config();

const cronService = container.resolve(CronManager);

const app = container.resolve(App);

const PORT = process.env.PORT || 3000;

const server = app.start(PORT);
