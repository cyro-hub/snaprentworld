import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:snaprent/core/models/location_state.dart';
import 'package:snaprent/core/providers/is_loading_provider.dart';

final locationProvider = StateNotifierProvider<LocationNotifier, UserLocation>((
  ref,
) {
  return LocationNotifier(ref);
});

class LocationNotifier extends StateNotifier<UserLocation> {
  final Ref ref;

  LocationNotifier(this.ref) : super(UserLocation()) {
    listenToServiceStatus();
  }

  void listenToServiceStatus() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (serviceEnabled) {
      await fetchAndSaveLocation();
    }

    Geolocator.getServiceStatusStream().listen((ServiceStatus status) async {
      if (status == ServiceStatus.enabled) {
        await fetchAndSaveLocation();
      }
    });
  }

  Future<bool> _loadSavedLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble('latitude');
      final lon = prefs.getDouble('longitude');
      final country = prefs.getString('country');
      final city = prefs.getString('city');
      final isoCountryCode = prefs.getString('isoCountryCode');

      if (lat != null && lon != null) {
        state = UserLocation(
          latitude: lat,
          longitude: lon,
          country: country,
          city: city,
          isoCountryCode: isoCountryCode,
        );
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> initialLocationCheck() async {
    ref.read(globalLoadingProvider.notifier).state = true;

    try {
      final locationHasLoaded = await _loadSavedLocation();

      if (!locationHasLoaded) {
        await fetchAndSaveLocation();
      }
    } catch (_) {
      // swallow errors, state will remain unchanged
    } finally {
      ref.read(globalLoadingProvider.notifier).state = false;
    }
  }

  Future<void> _saveLocation(UserLocation location) async {
    final prefs = await SharedPreferences.getInstance();
    if (location.latitude != null && location.longitude != null) {
      prefs.setDouble('latitude', location.latitude!);
      prefs.setDouble('longitude', location.longitude!);
      prefs.setString('country', location.country ?? '');
      prefs.setString('city', location.city ?? '');
      prefs.setString('isoCountryCode', location.isoCountryCode ?? '');
    }
  }

  Future<bool> fetchAndSaveLocation() async {
    state = state.copyWith(error: null, isLoading: true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled. Please enable them.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          state = state.copyWith(isLoading: false);
          return false;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks.first;
      UserLocation updatedLocation = UserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        country: place.country,
        city: place.locality,
        isoCountryCode: place.isoCountryCode,
        isLoading: false,
      );

      state = updatedLocation;
      await _saveLocation(updatedLocation);

      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  Future<void> fetchAndSaveLocationByCountry(String countryName) async {
    // state = state.copyWith(error: null, isLoading: true);

    if (countryName.trim().isEmpty) {
      state = state.copyWith(
        error: 'Country name cannot be empty.',
        isLoading: false,
      );
      return;
    }

    try {
      List<Location> locations = await locationFromAddress(countryName);
      if (locations.isEmpty) {
        throw 'Could not find coordinates for the provided country.';
      }

      Location location = locations.first;

      List<Placemark> placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isEmpty) {
        throw 'Could not determine place details for the country.';
      }

      Placemark place = placemarks.first;

      UserLocation updatedLocation = UserLocation(
        latitude: location.latitude,
        longitude: location.longitude,
        country: place.country,
        city: place.locality,
        isoCountryCode: place.isoCountryCode,
        isLoading: false,
      );

      state = updatedLocation;
      await _saveLocation(updatedLocation);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      if (state.isLoading) {
        state = state.copyWith(isLoading: false);
      }
    }
  }
}
