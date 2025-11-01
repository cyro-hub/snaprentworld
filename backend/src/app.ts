import express, { Application } from "express";
import "reflect-metadata";
import { injectable } from "tsyringe";
import AppRouter from "./routes/indexRouter";
import http, { Server } from "http";
import DbManager from "./managers/dbManager";
import GlobalErrorHandler from "./managers/globalErrorHandler";
import logger from "./managers/loggerManager";

@injectable()
class App {
  private app: Application;
  private server?: Server;

  constructor(
    private appRouter: AppRouter,
    private dbManager: DbManager,
    private globalErrorHandler: GlobalErrorHandler
  ) {
    this.app = express();
    this.initializeMiddleware();
    this.initializeRoutes();
    this.initializeErrorHandling();
    this.initializeDatabase();
  }

  private initializeMiddleware() {
    this.app.use(express.json());
    this.app.use(express.urlencoded({ extended: true }));

    if (process.env.NODE_ENV === "production") {
      this.app.set("trust proxy", 1);
    }
  }

  private initializeRoutes() {
    this.app.use("/api/v1", this.appRouter.appRouter);
  }

  private initializeErrorHandling() {
    this.app.use(this.globalErrorHandler.handle);
  }

  private async initializeDatabase() {
    await this.dbManager.connect();
  }

  public start(port: number | string = 3000): Server {
    this.server = http.createServer(this.app);

    process.on("uncaughtException", (err) => {
      logger.error("💥 Uncaught Exception", {
        message: err.message,
        stack: err.stack,
      });
      this.shutdown(1);
    });

    process.on("unhandledRejection", (reason: unknown) => {
      logger.error("⚠️ Unhandled Rejection", { reason });
      this.shutdown(1);
    });

    this.server.listen(port, () => {
      logger.info(`🚀 Server running on port ${port}`);
    });

    return this.server;
  }

  private shutdown(code: number) {
    logger.warn("🛑 Shutting down gracefully...");
    if (this.server) {
      this.server.close(async () => {
        await this.dbManager.disconnect?.();
        process.exit(code);
      });
    } else {
      process.exit(code);
    }
  }
}

export default App;
