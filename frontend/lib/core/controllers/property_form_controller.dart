import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/models/property_form_state/place_state.dart';
import 'package:snaprent/core/models/property_form_state/property.dart';
import 'package:snaprent/core/models/property_form_state/property_form_state.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/core/services/api_service.dart';

class PropertyFormNotifier extends StateNotifier<PropertyFormState> {
  final Ref ref;
  PropertyFormNotifier(this.ref) : super(const PropertyFormState());

  Future<void> init() async {
    resetProperty();
    await getCountry();
    await fetchPlaces();
  }

  Future<void> getCountry() async {
    final prefs = await SharedPreferences.getInstance();

    final country = prefs.getString('country');
    final lon = prefs.getDouble("longitude");
    final lat = prefs.getDouble("latitude");

    final effectiveCountry = country ?? "Cameroon";
    final currency = getCurrencySymbol(effectiveCountry);

    if (state.property == null) return;

    final updatedProperty = state.property!.copyWith(
      country: effectiveCountry,
      currency: currency,
      coordinates: [lon ?? 0.0, lat ?? 0.0],
    );

    state = state.copyWith(property: updatedProperty);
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
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            "An unexpected error occurred during file upload.",
            type: SnackbarType.error,
          );
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> onSubmit(VoidCallback nextPage) async {
    if (state.property == null) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            "Property details are missing. Cannot submit.",
            type: SnackbarType.error,
          );
      return;
    }

    final payload = state.property!.toMap();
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

        updateId(id);

        ref
            .read(snackbarNotifierProvider.notifier)
            .show(
              responseData["message"] ?? "Property submitted successfully.",
              type: SnackbarType.success,
            );
      }
      nextPage();
    } catch (error) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            "An unexpected error occurred during submission.",
            type: SnackbarType.error,
          );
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
          .put('properties/$propertyId', property.toMap());

      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            responseData["message"] ?? "Property updated successfully.",
            type: SnackbarType.success,
          );
    } catch (error) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show(
            "An unexpected error occurred during property update.",
            type: SnackbarType.error,
          );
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
        final updatedProperty = Property.fromMap(propertyData);
        state = state.copyWith(property: updatedProperty);
      } else {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show("Property not found.", type: SnackbarType.error);
      }
    } catch (e) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show("Error fetching property.", type: SnackbarType.error);
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> fetchPlaces({String? country, String? search}) async {
    state = state.copyWith(isLoading: true);

    try {
      final effectiveCountry = country ?? state.property?.country;

      final query = <String, dynamic>{};
      if (effectiveCountry != null && effectiveCountry.isNotEmpty) {
        query['country'] = effectiveCountry;
      }
      if (search != null && search.isNotEmpty) {
        query['search'] = search;
      }

      final response = await ref
          .read(apiServiceProvider)
          .get('utils/places', query);

      final List<dynamic>? data = response['data'];

      if (data != null && data.isNotEmpty) {
        final places = data.map((p) => Place.fromJson(p)).toList();
        state = state.copyWith(places: places);
      } else {
        state = state.copyWith(places: []);
      }
    } catch (e) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show("Error fetching places.", type: SnackbarType.error);
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void updateTitle(String title) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(title: title.trim()),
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

  void updateId(String id) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(property: currentProperty.copyWith(id: id.trim()));
  }

  void updateDescription(String description) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(description: description.trim()),
    );
  }

  void updateType(String type) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(type: type.trim()),
    );
  }

  void updateFloorLevel(String level) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(floorLevel: int.tryParse(level)),
    );
  }

  void updateSize(String size) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(property: currentProperty.copyWith(size: size));
  }

  void updateRentAmount(String amount) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(rentAmount: double.tryParse(amount)),
    );
  }

  void updateSecurityDeposit(String deposit) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(
        securityDeposit: double.tryParse(deposit),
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

  void updatePaymentFrequency(String frequency) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(paymentFrequency: frequency.trim()),
    );
  }

  void updateCountry(String country) {
    final currentProperty = state.property;
    if (currentProperty == null) return;

    final currency = getCurrencySymbol(country);

    state = state.copyWith(
      property: currentProperty.copyWith(
        country: country,
        currency: currency.trim(),
      ),
    );
  }

  void updateCity(String city) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(city: city.trim()),
    );
  }

  void updateBlock(String block) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(block: block.trim()),
    );
  }

  void updateStreet(String street) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(street: street.trim()),
    );
  }

  void updateLandmark(String landmark) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(landmark: landmark.trim()),
    );
  }

  void updateCoordinates(double lat, double lon) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(coordinates: [lon, lat]),
    );
  }

  void updateAgentName(String name) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(agentName: name.trim()),
    );
  }

  void updatePhone(String phone) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(phone: phone.trim()),
    );
  }

  void updateWhatsapp(String whatsapp) {
    final currentProperty = state.property;
    if (currentProperty == null) return;
    state = state.copyWith(
      property: currentProperty.copyWith(whatsapp: whatsapp.trim()),
    );
  }

  void updateAmenity(String key, dynamic value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;

    final updatedAmenities = Map<String, dynamic>.from(
      currentProperty.amenities ?? {},
    );
    updatedAmenities[key] = value;

    state = state.copyWith(
      property: currentProperty.copyWith(amenities: updatedAmenities),
    );
  }

  void updateHouseRule(String key, dynamic value) {
    final currentProperty = state.property;
    if (currentProperty == null) return;

    final updatedRules = Map<String, dynamic>.from(
      currentProperty.houseRules ?? {},
    );
    updatedRules[key] = value;

    state = state.copyWith(
      property: currentProperty.copyWith(houseRules: updatedRules),
    );
  }

  void resetProperty() {
    state = state.copyWith(property: Property());
  }
}

final propertyFormController =
    StateNotifierProvider<PropertyFormNotifier, PropertyFormState>(
      (ref) => PropertyFormNotifier(ref),
    );
