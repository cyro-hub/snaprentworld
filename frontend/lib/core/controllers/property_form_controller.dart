import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/models/property/amenities.dart';
import 'package:snaprent/core/models/property/houseRules.dart';
import 'package:snaprent/core/models/property/property.dart';
import 'package:snaprent/core/models/property_form_state/property_form_state.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/core/services/api_service.dart';

class PropertyFormNotifier extends StateNotifier<PropertyFormState> {
  final Ref ref;
  PropertyFormNotifier(this.ref) : super(const PropertyFormState());

  Future<void> init() async {
    resetProperty();
  }

  void resetProperty() {
    state = state.copyWith(property: Property.empty());
  }

  Future<void> onSubmit({required VoidCallback onNext}) async {
    if (state.property == null) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            "Property details are missing. Cannot submit.",
            type: SnackbarType.error,
          );
      return;
    }

    final payload = state.property!.toJson();

    if (payload.isEmpty) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            "Property data is empty. Cannot submit.",
            type: SnackbarType.error,
          );
      return;
    }

    state = state.copyWith(isLoading: true);

    try {
      final responseData = await ref
          .read(apiServiceProvider)
          .post('properties', payload);

      if (responseData is Map<String, dynamic> &&
          responseData["success"] == true) {
        final dataContent = responseData["data"] as Map<String, dynamic>?;
        final id = dataContent?["_id"];

        if (id != null) {
          updateId(id);
        }

        ref
            .read(snackbarNotifierProvider.notifier)
            .show(
              responseData["message"] ?? "Property submitted successfully.",
              type: SnackbarType.success,
            );

        onNext();
      }
    } catch (error) {
      if (error is! DioException) {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show(
              "An unexpected error occurred during submission.",
              type: SnackbarType.error,
            );
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> onSubmitFiles(List<dynamic> files) async {
    final propertyId = state.property?.id;

    if (propertyId == null || propertyId.isEmpty) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            "Error: Property ID is missing. Cannot upload files.",
            type: SnackbarType.warning,
          );
      return;
    }

    if (files.isEmpty) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show("Please select files to upload.", type: SnackbarType.warning);
      return;
    }

    state = state.copyWith(isLoading: true);

    try {
      final responseData = await ref
          .read(apiServiceProvider)
          .uploadPropertyFiles(propertyId, files: files);

      if (responseData is Map<String, dynamic> &&
          responseData["success"] == true) {
        final dataContent = responseData["data"] as Map<String, dynamic>?;

        if (dataContent != null) {
          final uploadedImages = List<String>.from(dataContent["images"] ?? []);
          final uploadedVideos = List<String>.from(dataContent["videos"] ?? []);

          if (uploadedImages.isNotEmpty) {
            updateImages(uploadedImages);
          }
          if (uploadedVideos.isNotEmpty) {
            updateVideos(uploadedVideos);
          }
        }
      }
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            responseData["message"] ?? "Files uploaded successfully.",
            type: SnackbarType.success,
          );
    } catch (error) {
      if (error is! DioException) {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show(
              "An unexpected error occurred during file upload.",
              type: SnackbarType.error,
            );
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> onSubmitPropertyUpdates() async {
    final property = state.property;
    final propertyId = property?.id;

    if (property == null || propertyId == null || propertyId.isEmpty) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            "Cannot update: Property data or ID is missing.",
            type: SnackbarType.error,
          );
      return;
    }

    state = state.copyWith(isLoading: true);

    try {
      final responseData = await ref
          .read(apiServiceProvider)
          .put('properties/$propertyId', property.toJson());

      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            responseData["message"] ?? "Property updated successfully.",
            type: SnackbarType.success,
          );
    } catch (error) {
      if (error is! DioException) {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show(
              "An unexpected error occurred during property update.",
              type: SnackbarType.error,
            );
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> fetchProperty(String id) async {
    if (id.isEmpty) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show("Property ID is required.", type: SnackbarType.error);
      return;
    }

    state = state.copyWith(isLoading: true);

    try {
      final responseData = await ref.read(apiServiceProvider).get(
        '/properties',
        {"_id": id},
      );

      if (responseData is! Map<String, dynamic> ||
          responseData["success"] != true) {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show(
              responseData["message"] ?? "Failed to fetch property details.",
              type: SnackbarType.error,
            );
        return;
      }

      final propertyData = responseData["data"] as Map<String, dynamic>?;

      if (propertyData != null) {
        final updatedProperty = Property.fromJson(propertyData);
        state = state.copyWith(updatingProperty: updatedProperty);
      } else {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show("Property not found.", type: SnackbarType.error);
      }
    } catch (error) {
      if (error is! DioException) {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show("Error fetching property.", type: SnackbarType.error);
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void updatePropertyFromDraft(Map<String, dynamic> draftData) {
    final draftProperty = Property.fromJson(draftData);
    state = state.copyWith(property: draftProperty);
  }

  // --- CORE PROPERTY UPDATES (Page 1, 2, 3, 15) ---

  void updateId(String id) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(property: currentProperty.copyWith(id: id.trim()));
  }

  void updateTitle(String title) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(title: title.trim()),
    );
  }

  void updateDescription(String description) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(description: description.trim()),
    );
  }

  void updateCategory(String category) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(category: category.trim()),
    );
  }

  void updateType(String type) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(type: type.trim()),
    );
  }

  void updateTypeId(String id) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(typeId: id.trim()),
    );
  }

  void updateSubType(String? subType, String? subTypeId) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        subType: subType,
        subTypeId: subTypeId ?? '',
      ),
    );
  }

  void updateSubTypeId(String id) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(subTypeId: id.trim()),
    );
  }

  void updateYearBuilt(String? year) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        yearBuilt: year == null || year.isEmpty ? null : int.tryParse(year),
      ),
    );
  }

  void updateImages(List<String> images) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(property: currentProperty.copyWith(images: images));
  }

  void updateVideos(List<String> videos) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(property: currentProperty.copyWith(videos: videos));
  }

  void updateSize(String size) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(property: currentProperty.copyWith(size: size));
  }

  void updateFloorLevel(String? level) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        floorLevel: level == null || level.isEmpty ? null : int.tryParse(level),
      ),
    );
  }

  void updateBedrooms(String? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        bedrooms: value == null || value.isEmpty ? null : int.tryParse(value),
      ),
    );
  }

  void updateBathrooms(String? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        bathrooms: value == null || value.isEmpty ? null : int.tryParse(value),
      ),
    );
  }

  void updateLivingRooms(String? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        livingRooms: value == null || value.isEmpty
            ? null
            : int.tryParse(value),
      ),
    );
  }

  void updateBalconies(String? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        balconies: value == null || value.isEmpty ? null : int.tryParse(value),
      ),
    );
  }

  // --- LOCATION UPDATES (Page 6, 7) ---

  void updateCountry(String country) {
    final currentProperty = state.property;
    if (currentProperty == null) return;

    final currency = getCurrencySymbol(country);

    state = state.copyWith(
      property: currentProperty.copyWith(
        currency: currency.trim(),
        location: currentProperty.location.copyWith(country: country),
      ),
    );
  }

  void updateCity(String city) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        location: currentProperty.location.copyWith(city: city.trim()),
      ),
    );
  }

  void updateBlock(String block) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        location: currentProperty.location.copyWith(block: block.trim()),
      ),
    );
  }

  void updateStreet(String street) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        location: currentProperty.location.copyWith(street: street.trim()),
      ),
    );
  }

  void updateLandmark(String landmark) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        location: currentProperty.location.copyWith(landmark: landmark.trim()),
      ),
    );
  }

  void updateCoordinates(double lat, double lon) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        location: currentProperty.location.copyWith(coordinates: [lon, lat]),
      ),
    );
  }

  // --- FINANCIALS (Page 8, 9) ---

  void updateAmount(String? amount) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        // Safely parse, defaulting to 0 if null or unparseable
        amount: amount == null || amount.isEmpty
            ? 0
            : int.tryParse(amount) ?? 0,
      ),
    );
  }

  void updateSecurityDeposit(String? deposit) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        // Safely parse, defaulting to 0 if null or unparseable
        securityDeposit: deposit == null || deposit.isEmpty
            ? 0
            : int.tryParse(deposit) ?? 0,
      ),
    );
  }

  void updateCurrency(String currency) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(currency: currency.trim()),
    );
  }

  void updatePaymentFrequency(String? frequency) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(paymentFrequency: frequency?.trim()),
    );
  }

  void updateNegotiable(bool negotiable) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(negotiable: negotiable),
    );
  }

  Amenities _getSafeAmenities(Property? property) {
    final amenities = property?.amenities ?? Amenities();
    return amenities.copyWith(
      essentials:
          amenities.essentials ??
          Essentials(electricity: false, waterAvailable: false),
      facilities: amenities.facilities ?? Facilities(),
      features: amenities.features ?? Features(),
    );
  }

  void updateAmenity(Amenities newAmenities) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: newAmenities),
    );
  }

  // ESSENTIALS (Page 10)
  void updateEssentialElectricity(bool value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedEssentials = safeAmenities.essentials!.copyWith(
      electricity: value,
    );
    final updatedAmenities = safeAmenities.copyWith(
      essentials: updatedEssentials,
    );
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  void updateEssentialWaterAvailable(bool value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedEssentials = safeAmenities.essentials!.copyWith(
      waterAvailable: value,
    );
    final updatedAmenities = safeAmenities.copyWith(
      essentials: updatedEssentials,
    );
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  void updateEssentialMeterType(String? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedEssentials = safeAmenities.essentials!.copyWith(
      meterType: value,
    );
    final updatedAmenities = safeAmenities.copyWith(
      essentials: updatedEssentials,
    );
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  void updateEssentialInternet(bool? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedEssentials = safeAmenities.essentials!.copyWith(
      internet: value,
    );
    final updatedAmenities = safeAmenities.copyWith(
      essentials: updatedEssentials,
    );
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  // FACILITIES (Page 11)
  void updateFacilityToilet(String? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedFacilities = safeAmenities.facilities!.copyWith(toilet: value);
    final updatedAmenities = safeAmenities.copyWith(
      facilities: updatedFacilities,
    );
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  void updateFacilityBathroom(String? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedFacilities = safeAmenities.facilities!.copyWith(
      bathroom: value,
    );
    final updatedAmenities = safeAmenities.copyWith(
      facilities: updatedFacilities,
    );
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  void updateFacilityKitchen(String? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedFacilities = safeAmenities.facilities!.copyWith(
      kitchen: value,
    );
    final updatedAmenities = safeAmenities.copyWith(
      facilities: updatedFacilities,
    );
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  // FEATURES (Page 12 & 13)
  void updateFeatureFurnished(bool? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedFeatures = safeAmenities.features!.copyWith(furnished: value);
    final updatedAmenities = safeAmenities.copyWith(features: updatedFeatures);
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  void updateFeatureParking(bool? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedFeatures = safeAmenities.features!.copyWith(parking: value);
    final updatedAmenities = safeAmenities.copyWith(features: updatedFeatures);
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  void updateFeatureBalcony(bool? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedFeatures = safeAmenities.features!.copyWith(balcony: value);
    final updatedAmenities = safeAmenities.copyWith(features: updatedFeatures);
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  void updateFeatureCeilingFan(bool? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedFeatures = safeAmenities.features!.copyWith(ceilingFan: value);
    final updatedAmenities = safeAmenities.copyWith(features: updatedFeatures);
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  void updateFeatureTiledFloor(bool? value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    final safeAmenities = _getSafeAmenities(currentProperty);
    final updatedFeatures = safeAmenities.features!.copyWith(tiledFloor: value);
    final updatedAmenities = safeAmenities.copyWith(features: updatedFeatures);
    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  // --- HOUSE RULES UPDATES

  void updateHouseRulesSmokingAllowed(bool? value) {
    final current = state.property;
    if (current == null) return;

    final rules = current.houseRules ?? HouseRules.empty();

    final updated = rules.copyWith(smokingAllowed: value);

    state = state.copyWith(property: current.copyWith(houseRules: updated));
  }

  void updateHouseRulesPetAllowed(bool? value) {
    final current = state.property;
    if (current == null) return;

    final rules = current.houseRules ?? HouseRules.empty();

    final updated = rules.copyWith(petsAllowed: value);

    state = state.copyWith(property: current.copyWith(houseRules: updated));
  }

  void updateHouseRulesVisitorsAllowed(bool? value) {
    final current = state.property;
    if (current == null) return;

    final rules = current.houseRules ?? HouseRules.empty();

    final updated = rules.copyWith(visitorsAllowed: value);

    state = state.copyWith(property: current.copyWith(houseRules: updated));
  }

  void updateHouseRulesQuietHours(String? value) {
    final current = state.property;
    if (current == null) return;

    final rules = current.houseRules ?? HouseRules.empty();

    final updated = rules.copyWith(quietHours: value);

    state = state.copyWith(property: current.copyWith(houseRules: updated));
  }

  // --- CONTACT UPDATES (Page 14) ---

  void updateAgentName(String name) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        contact: currentProperty.contact.copyWith(agentName: name.trim()),
      ),
    );
  }

  void updatePhone(String phone) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        contact: currentProperty.contact.copyWith(phone: phone.trim()),
      ),
    );
  }

  void updateWhatsapp(String whatsapp) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        contact: currentProperty.contact.copyWith(whatsapp: whatsapp.trim()),
      ),
    );
  }

  void updateEmail(String email) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        contact: currentProperty.contact.copyWith(email: email.trim()),
      ),
    );
  }
}

// --- PROVIDER DEFINITION ---
final propertyFormController =
    StateNotifierProvider<PropertyFormNotifier, PropertyFormState>(
      (ref) => PropertyFormNotifier(ref),
    );
