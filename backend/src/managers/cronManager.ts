import { injectable } from "tsyringe";
import cron from "node-cron";
import { PropertyServices } from "../services/property/propertyService";

@injectable()
export default class CronManager {
  constructor(private propertyService: PropertyServices) {
    this.init();
  }

  private init() {
    cron.schedule("0 0 * * *", async () => {
      await this.propertyService.changeStatusCronOperation();
    });

    //schedule to run every 2days in the noon
    cron.schedule("0 12 */2 * *", async () => {});

    // Example: run every hour
    cron.schedule("0 * * * *", async () => {
      // console.log("Running hourly cron job...");
    });
  }
}
