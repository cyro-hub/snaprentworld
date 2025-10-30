import express, { Application } from "express";
import "reflect-metadata";
import { injectable } from "tsyringe";
import AppRouter from "./routes/indexRouter";
import mongoose from "mongoose";
import http, { Server } from "http";

@injectable()
class App {
  private app: Application;
  private server?: Server;

  constructor(private appRouter: AppRouter) {
    this.app = express();
    this.initializeMiddleware();
    this.initializeRoutes();
    this.connectDB();
  }

  private initializeMiddleware() {
    this.app.use(express.json());
    this.app.use(express.urlencoded({ extended: true }));
  }

  private initializeRoutes() {
    this.app.use("/api/v1", this.appRouter.appRouter);
  }

  private async connectDB() {
    try {
      await mongoose.connect(
        process.env.MONGODB_URI || "mongodb://localhost:27017/yourdbname"
      );
      console.log(`mongoDB Connected`);
    } catch (error) {
      console.error(`Error: ${(error as Error).message}`);
      process.exit(1);
    }
  }

  public start(port: number | string = 3000): Server {
    this.server = http.createServer(this.app);
    this.server.listen(port, () => {
      console.log(`Server is running on port ${port}`);
    });
    return this.server;
  }
}

export default App;
