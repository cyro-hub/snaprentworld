import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/property_form_controller.dart';
import 'package:snaprent/core/models/property/draft_property.dart';
import 'package:snaprent/core/models/property/property.dart';
import 'package:snaprent/core/providers/is_loading_provider.dart';
import '../services/api_service.dart';

final propertyDraftProvider =
    StateNotifierProvider<
      PropertyDraftController,
      AsyncValue<PropertyDraftModel?>
    >((ref) => PropertyDraftController(ref));

class PropertyDraftController
    extends StateNotifier<AsyncValue<PropertyDraftModel?>> {
  final Ref ref;

  PropertyDraftController(this.ref) : super(const AsyncValue.data(null));

  Future<void> fetchDraft() async {
    try {
      ref.read(globalLoadingProvider.notifier).state = true;

      state = const AsyncValue.loading();

      final res = await ref.read(apiServiceProvider).get('/properties/drafts');

      if (res['success'] == true && res['data'] != null) {
        state = AsyncValue.data(PropertyDraftModel.fromJson(res['data']));
        final draftProperty = state.value!.data;

        final propertyFormNotifier = ref.read(propertyFormController.notifier);

        propertyFormNotifier.updatePropertyFromDraft(draftProperty);
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    } finally {
      ref.read(globalLoadingProvider.notifier).state = false;
    }
  }

  Future<void> saveDraft({required Map<String, dynamic> data}) async {
    try {
      // ref.read(globalLoadingProvider.notifier).state = true;
      state = const AsyncValue.loading();

      await ref.read(apiServiceProvider).post('/properties/drafts/save', data);

      state = AsyncValue.data(
        state.value?.copyWith(step: data['step'], data: data),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    } finally {
      // ref.read(globalLoadingProvider.notifier).state = false;
    }
  }

  Future<void> saveStep(String stepName) async {
    state = AsyncValue.data(state.value?.copyWith(step: stepName));
  }

  Map<String, dynamic> buildStep1Draft(Property property) {
    return {
      "data": {
        "category": property.category,
        "type": property.type,
        "typeId": property.typeId,
        "subType": property.subType,
        "subTypeId": property.subTypeId,
      },
      "step": state.value?.step ?? PropertyStep.category.name,
    };
  }

  Map<String, dynamic> buildStep2Draft(Property property) {
    return {
      "data": {
        "title": property.title,
        "description": property.description,
        "size": property.size,
        "yearBuilt": property.yearBuilt,
        "floorLevel": property.floorLevel,
      },
      "step": state.value?.step ?? PropertyStep.about.name,
    };
  }

  Map<String, dynamic> buildStep3Draft(Property property) {
    return {
      "data": {
        "bedrooms": property.bedrooms,
        "bathrooms": property.bathrooms,
        "livingRooms": property.livingRooms,
        "balconies": property.balconies,
      },
      "step": state.value?.step ?? PropertyStep.interior.name,
    };
  }

  Map<String, dynamic> buildStep4Draft(Property property) {
    return {
      "data": {
        "amount": property.amount,
        "securityDeposit": property.securityDeposit,
        "negotiable": property.negotiable,
        "paymentFrequency": property.paymentFrequency,
      },
      "step": state.value?.step ?? PropertyStep.financial.name,
    };
  }

  Map<String, dynamic> buildStep5Draft(Property property) {
    return {
      "data": {
        "location": {
          "coordinates": property.location.coordinates
              .map((e) => (e is int) ? e.toDouble() : e)
              .toList(),
        },
      },
      "step": state.value?.step ?? PropertyStep.location.name,
    };
  }

  Map<String, dynamic> buildStep6Draft(Property property) {
    return {
      "data": {
        "amenities": {
          "essentials": {
            "electricity": property.amenities?.essentials?.electricity ?? false,
            "internet": property.amenities?.essentials?.internet ?? false,
            "waterAvailable":
                property.amenities?.essentials?.waterAvailable ?? false,
            "meterType": property.amenities?.essentials?.meterType ?? "none",
          },
          "facilities": {
            "bathroom": property.amenities?.facilities?.bathroom ?? "none",
            "toilet": property.amenities?.facilities?.toilet ?? "none",
            "kitchen": property.amenities?.facilities?.kitchen ?? "none",
          },
          "features": {
            "furnished": property.amenities?.features?.furnished ?? false,
            "parking": property.amenities?.features?.parking ?? false,
            "balcony": property.amenities?.features?.balcony ?? false,
            "ceilingFan": property.amenities?.features?.ceilingFan ?? false,
            "tiledFloor": property.amenities?.features?.tiledFloor ?? false,
          },
        },
      },
      "step": state.value?.step,
    };
  }

  // Map<String, dynamic> buildStep7Draft(Property property) {
  //   return {
  //     "amenities": {
  //       "facilities": {
  //         "bathroom": property.amenities?.facilities?.bathroom ?? "none",
  //         "toilet": property.amenities?.facilities?.toilet ?? "none",
  //         "kitchen": property.amenities?.facilities?.kitchen ?? "none",
  //       },
  //     },
  //   };
  // }

  // Map<String, dynamic> buildStep8Draft(Property property) {
  //   return {
  //     "amenities": {
  //       "features": {
  //         "furnished": property.amenities?.features?.furnished ?? false,
  //         "parking": property.amenities?.features?.parking ?? false,
  //         "balcony": property.amenities?.features?.balcony ?? false,
  //         "ceilingFan": property.amenities?.features?.ceilingFan ?? false,
  //         "tiledFloor": property.amenities?.features?.tiledFloor ?? false,
  //       },
  //     },
  //   };
  // }

  Map<String, dynamic> buildStep9Draft(Property property) {
    return {
      "data": {
        "houseRules": {
          "smokingAllowed": property.houseRules?.smokingAllowed ?? false,
          "petsAllowed": property.houseRules?.petsAllowed ?? false,
          "visitorsAllowed": property.houseRules?.visitorsAllowed ?? false,
          "quietHours": property.houseRules?.quietHours,
        },
      },
      "step": state.value?.step ?? PropertyStep.rules.name,
    };
  }

  Map<String, dynamic> buildStep10Draft(Property property) {
    return {
      "data": {
        "contact": {
          "agentName": property.contact.agentName,
          "phone": property.contact.phone,
          "whatsapp": property.contact.whatsapp,
          "email": property.contact.email,
        },
      },
      "step": state.value?.step ?? PropertyStep.contact.name,
    };
  }
}
