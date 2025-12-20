import { injectable } from "tsyringe";
import {
  PropertyDraft,
  PropertyDraftDocument,
  PropertyStep,
} from "../../models/property/propertyDraft";
import { Services } from "../services";

@injectable()
export class PropertyDraftServices extends Services<PropertyDraftDocument> {
  constructor() {
    super(PropertyDraft);
  }

  async saveDraft(
    userId: string,
    step: PropertyStep,
    data: Record<string, any>
  ) {
    const validatedUserId = this.validateObjectId(userId);

    this.validateStep(step, data);

    let draft = await this.model.findOne({
      userId: validatedUserId,
      completed: false,
    });

    if (!draft) {
      draft = await this.model.create({ userId: validatedUserId, step, data });
    } else {
      draft.step = step;
      draft.data = { ...draft.data, ...data };
      draft.updatedAt = new Date();
      await draft.save();
    }

    return draft;
  }

  async getActiveDraft(userId: string) {
    const validatedUserId = await this.validateObjectId(userId);

    return this.model.findOne({
      userId: validatedUserId,
      completed: false,
    });
  }

  private validateStep(step: string, data: any): void {
    switch (step) {
      case PropertyStep.CATEGORY:
        if (!data.category) throw new Error("Category is required");
        if (!data.type) throw new Error("Property type is required");
        if (!data.subType) throw new Error("Property subType is required");
        break;

      case PropertyStep.ABOUT:
        if (!data.title) throw new Error("Title is required");
        if (!data.description) throw new Error("Description is required");
        if (!data.size) throw new Error("Size is required");
        break;

      case PropertyStep.INTERIOR:
        if (!data.bedrooms) throw new Error("Bedroom is required");
        break;

      case PropertyStep.LOCATION:
        if (!data.location.coordinates)
          throw new Error("Pin the marker on the map to set location ");
        break;

      case PropertyStep.CONTACT:
        if (!data.contact) throw new Error("Contact section is required");
        if (!data.contact.agentName)
          throw new Error("Contact agentName is required");
        if (!data.contact.phone) throw new Error("Contact phone is required");
        if (!data.contact.whatsapp)
          throw new Error("Contact whatsapp is required");
        if (!data.contact.email) throw new Error("Contact email is required");
        break;

      default:
        break;
    }
  }

  //   async completeDraft(userId: string) {
  //     const validatedUserId = await this.validateObjectId(userId);

  //     const draft = await this.model.findOne({
  //       validatedUserId,
  //       completed: false,
  //     });

  //     if (!draft) return null;

  //     draft.completed = true;
  //     await draft.save();

  //     return draft;
  //   }
}
