import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:snaprent/core/mock_data.dart';
import 'package:snaprent/core/models/explore_state/explore_state.dart';
import 'package:snaprent/core/models/explore_state/property.dart';
import 'package:snaprent/core/models/home_state/property.dart' as home;
import 'package:snaprent/core/providers/location_provider.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/core/services/api_service.dart';
import 'package:snaprent/screens/tab_screens/explore_widget/marker_property_widget.dart';
import 'dart:math';

class ExploreController extends StateNotifier<ExploreState> {
  final Ref ref;
  Timer? _debounce;
  LatLng? _lastFetchCenter;

  ExploreController(this.ref) : super(ExploreState());

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> init(
    LatLng initialLocation,
    Function(String) onMarkerTap,
  ) async {
    _lastFetchCenter = initialLocation;
    await searchProperties(center: initialLocation, onMarkerTap: onMarkerTap);
  }

  Future<void> searchProperties({
    LatLng? center,
    String? query,
    String? type,
    required Function(String) onMarkerTap,
  }) async {
    if (state.isLoading) return;

    final userLocation = ref.read(locationProvider);
    final LatLng targetLocation;
    if (center != null) {
      targetLocation = center;
    } else if (userLocation.latitude != null &&
        userLocation.longitude != null) {
      targetLocation = LatLng(userLocation.latitude!, userLocation.longitude!);
    } else {
      targetLocation = const LatLng(4.0511, 9.7679);
    }

    state = state.copyWith(isLoading: true);

    final Map<String, String> searchData = {
      "search": query ?? state.searchQuery ?? "",
      "propertyType": type ?? state.selectedPropertyType ?? "",
      "lon": targetLocation.longitude.toString(),
      "lat": targetLocation.latitude.toString(),
    };

    try {
      final response = await ref
          .read(apiServiceProvider)
          .get('properties/explore', searchData);

      if (response != null && response['data'] is List) {
        final List rawProperties = response['data'];

        final List<Property> newProperties = rawProperties
            .map((json) => Property.fromJson(json))
            .toList();

        Set<Marker> newMarkers = {};

        final markerFutures = newProperties.map((property) async {
          final lat = property.location.coordinates[1];
          final lon = property.location.coordinates[0];

          final propertyType = propertyTypes.firstWhere(
            (item) => item["name"] == property.type.name,
            orElse: () => {"icon": Icons.help},
          );

          final IconData iconData = propertyType["icon"] as IconData;
          final BitmapDescriptor customIcon = await getCustomMarkerIcon(
            iconData,
          );

          return Marker(
            markerId: MarkerId(property.id),
            position: LatLng(lat, lon),
            icon: customIcon,
            onTap: () {
              onMarkerTap(property.id);
            },
          );
        }).toList();

        newMarkers = (await Future.wait(markerFutures)).toSet();

        state = state.copyWith(
          propertyMarkers: newMarkers,
          properties: newProperties,
        );
      } else {
        state = state.copyWith(propertyMarkers: {}, properties: []);
      }
    } catch (e) {
      state = state.copyWith(propertyMarkers: {}, properties: []);
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void setSelectedPropertyType(String? type, Function(String) onMarkerTap) {
    if (state.selectedPropertyType == type) {
      if (type != null) return;
    }

    state = state.copyWith(selectedPropertyType: type);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      searchProperties(onMarkerTap: onMarkerTap);
    });
  }

  Future<home.Property?> fetchProperty(String id) async {
    try {
      final data = await ref.read(apiServiceProvider).get('/properties', {
        "_id": id,
      });

      final property = data["data"] as Map<String, dynamic>?;

      if (property != null) {
        return home.Property.fromJson(property);
      }
      return null;
    } catch (e, _) {
      ref
          .read(snackbarNotifierProvider.notifier)
          .show("Error fetching property", type: SnackbarType.error);

      return null;
    }
  }

  void setSearchQuery(String query) {
    if (state.searchQuery == query) return;
    state = state.copyWith(searchQuery: query);
  }

  void onCameraMove(CameraPosition pos, Function(String) onMarkerTap) {
    final LatLng newCenter = pos.target;

    const double minDistance = 0.0005;

    if (_lastFetchCenter == null ||
        _distanceBetween(_lastFetchCenter!, newCenter) > minDistance) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 700), () {
        _lastFetchCenter = newCenter;
        searchProperties(center: _lastFetchCenter, onMarkerTap: onMarkerTap);
      });
    }
  }

  double _distanceBetween(LatLng a, LatLng b) {
    final dx = a.latitude - b.latitude;
    final dy = a.longitude - b.longitude;
    return sqrt(dx * dx + dy * dy);
  }
}

final exploreControllerProvider =
    StateNotifierProvider<ExploreController, ExploreState>(
      (ref) => ExploreController(ref),
    );
