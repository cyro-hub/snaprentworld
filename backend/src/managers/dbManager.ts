import mongoose from "mongoose";
import { injectable } from "tsyringe";
import logger from "./loggerManager";

@injectable()
export default class DbManager {
  private readonly uri =
    process.env.MONGODB_URI || "mongodb://localhost:27017/yourdbname";

  public async connect(retries = 5, delay = 3000): Promise<void> {
    try {
      mongoose.set("strictQuery", false);
      await mongoose.connect(this.uri);
      logger.info("✅ MongoDB Connected");
    } catch (error) {
      logger.error("❌ MongoDB Connection Failed", {
        message: (error as Error).message,
      });

      if (retries > 0) {
        logger.warn(
          `Retrying to connect in ${delay / 1000}s... (${retries} retries left)`
        );
        await new Promise((res) => setTimeout(res, delay));
        return this.connect(retries - 1, delay);
      }

      logger.error(
        "💥 Could not connect to MongoDB after multiple attempts. Exiting..."
      );
      process.exit(1);
    }
  }

  public async disconnect(): Promise<void> {
    try {
      await mongoose.connection.close();
      logger.info("🧩 Database disconnected");
    } catch (error) {
      logger.error("⚠️ Error while disconnecting from MongoDB", {
        message: (error as Error).message,
      });
    }
  }
}
