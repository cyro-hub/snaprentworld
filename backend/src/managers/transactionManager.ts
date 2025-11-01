import mongoose from "mongoose";
import { injectable } from "tsyringe";

@injectable()
export default class TransactionManager {
  public session: mongoose.ClientSession | null = null;

  async createAndStartTransaction() {
    try {
      this.session = await mongoose.startSession();
      await this.session.startTransaction();
    } catch (error) {
      throw new Error("Error starting transaction.");
    }
  }

  async abortTransaction() {
    if (this.session) {
      try {
        await this.session.abortTransaction();
        this.session = null;
      } catch (error) {
        throw new Error("Error aborting transaction.");
      }
    }
  }

  async commitTransaction() {
    if (this.session) {
      try {
        await this.session.commitTransaction();
        this.session = null;
      } catch (error) {
        throw new Error("Error committing transaction.");
      }
    }
  }

  async withTransaction<T>(callback: () => Promise<T>): Promise<T> {
    try {
      await this.createAndStartTransaction();
      const result = await callback();

      await this.commitTransaction();
      return result;
    } catch (error) {
      await this.abortTransaction();

      throw error;
    }
  }
}
