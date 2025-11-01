import { Request, Response, NextFunction } from "express";
import { injectable } from "tsyringe";

@injectable()
export default class GlobalErrorHandler {
  public handle(err: any, req: Request, res: Response, next: NextFunction) {
    console.error("🔥 Global Error Handler:", err);

    const statusCode = err.statusCode || 500;
    const message = err.message || "Internal Server Error";

    res.status(statusCode).json({
      success: false,
      message,
    });
  }
}
