import { Router } from "express";
import { injectable } from "tsyringe";
import PropertyTypeController from "../controllers/propertyTypeController";

@injectable()
export default class PropertyTypeRouter {
  public router: Router;

  constructor(private readonly propertyTypeController: PropertyTypeController) {
    this.router = Router();
    this.initRoutes();
  }

  private initRoutes(): void {
    this.router
      .route("/")
      .post(this.propertyTypeController.createType)
      .get(this.propertyTypeController.getActiveTypes);

    this.router.route("/:id").get(this.propertyTypeController.getTypeById);

    this.router
      .route("/:typeId/subtype")
      .post(this.propertyTypeController.addSubtype);

    this.router
      .route("/:typeId/subtype/:subtypeId")
      .delete(this.propertyTypeController.removeSubtype);

    // this.router
    //   .route("/:typeId/subtype/:subtypeId/deactivate")
    //   .patch(this.propertyTypeController.deactivateSubtype);
  }
}
