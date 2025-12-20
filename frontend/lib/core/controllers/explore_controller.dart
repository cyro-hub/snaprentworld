import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:snaprent/core/models/explore_state/explore_property_filter.dart';
import 'package:snaprent/core/models/explore_state/explore_state.dart';
import 'package:snaprent/core/models/property/property.dart';
import 'package:snaprent/core/providers/location_provider.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/core/services/api_service.dart';
import 'package:snaprent/screens/tab_screens/explore_widget/marker_property_widget.dart';

class ExploreController extends StateNotifier<ExploreState> {
  final Ref ref;
  Timer? _debounce;
  LatLng? _lastFetchCenter;

  ExploreController(this.ref) : super(const ExploreState());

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
    await searchProperties(onMarkerTap: onMarkerTap);
  }

  LatLng _getSearchCenter() {
    final userLocation = ref.read(locationProvider);
    if (state.filter.center != null) return state.filter.center!;
    if (userLocation.latitude != null && userLocation.longitude != null) {
      return LatLng(userLocation.latitude!, userLocation.longitude!);
    }
    return const LatLng(4.0511, 9.7679);
  }

  Future<void> searchProperties({required Function(String) onMarkerTap}) async {
    if (state.isLoading) return;

    final filter = state.filter;
    final targetLocation = _getSearchCenter();

    state = state.copyWith(isLoading: true);

    final Map<String, String> searchData = {
      "searchQuery": filter.searchQuery ?? "",
      "subTypes": filter.types?.join(",") ?? "",
      "proximity": filter.proximity.toString(),
      "lon": targetLocation.longitude.toString(),
      "lat": targetLocation.latitude.toString(),
    };

    try {
      final response = await ref
          .read(apiServiceProvider)
          .get('properties/explore', searchData);

      if (response != null && response['data'] is List) {
        final List<Property> newProperties = (response['data'] as List)
            .map((json) => Property.fromJson(json))
            .toList();

        final markers = await Future.wait(
          newProperties.map((property) async {
            final lat = property.location.coordinates[1];
            final lon = property.location.coordinates[0];
            return Marker(
              markerId: MarkerId(property.id),
              position: LatLng(lat, lon),
              icon: await getCustomMarkerIcon(),
              onTap: () => onMarkerTap(property.id),
            );
          }),
        );

        state = state.copyWith(
          properties: newProperties,
          propertyMarkers: markers.toSet(),
        );
      } else {
        state = state.copyWith(properties: [], propertyMarkers: {});
      }
    } catch (_) {
      state = state.copyWith(properties: [], propertyMarkers: {});
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void _updateFilter(
    ExplorePropertyFilter Function(ExplorePropertyFilter) update,
    Function(String) onMarkerTap,
  ) {
    final newFilter = update(state.filter); // <-- get the new filter
    print("Updating filter: ${newFilter.searchQuery}");
    state = state.copyWith(filter: newFilter);
    _refreshWithDebounce(onMarkerTap);
  }

  void setSearchQuery(String query, Function(String) onMarkerTap) =>
      _updateFilter((f) => f.copyWith(searchQuery: query), onMarkerTap);

  void setSelectedTypes(Set<String> types, Function(String) onMarkerTap) =>
      _updateFilter((f) => f.copyWith(types: types), onMarkerTap);

  void togglePropertyType(String typeId, Function(String) onMarkerTap) {
    final current = {...(state.filter.types ?? {})};
    if (current.contains(typeId)) {
      current.remove(typeId);
    } else {
      current.add(typeId);
    }
    setSelectedTypes(current, onMarkerTap);
  }

  void setProximity(double value, Function(String) onMarkerTap) =>
      _updateFilter((f) => f.copyWith(proximity: value), onMarkerTap);

  void onCameraMove(CameraPosition pos, Function(String) onMarkerTap) {
    final LatLng newCenter = pos.target;
    const minMove = 0.0005;

    if (_lastFetchCenter == null ||
        _distanceBetween(_lastFetchCenter!, newCenter) > minMove) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 700), () {
        _lastFetchCenter = newCenter;

        // update filter center
        state = state.copyWith(
          filter: state.filter.copyWith(center: newCenter),
        );

        searchProperties(onMarkerTap: onMarkerTap);
      });
    }
  }

  double _distanceBetween(LatLng a, LatLng b) {
    final dx = a.latitude - b.latitude;
    final dy = a.longitude - b.longitude;
    return sqrt(dx * dx + dy * dy);
  }

  Future<Property?> fetchProperty(String id) async {
    try {
      final data = await ref.read(apiServiceProvider).get('/properties', {
        "_id": id,
      });
      if (data["data"] is Map<String, dynamic>) {
        return Property.fromJson(data["data"]);
      }
      return null;
    } catch (error) {
      if (error is! DioException) {
        ref
            .read(snackbarNotifierProvider.notifier)
            .show("Error fetching property", type: SnackbarType.error);
      }
      return null;
    }
  }

  void _refreshWithDebounce(Function(String) onMarkerTap) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => searchProperties(onMarkerTap: onMarkerTap),
    );
  }
}

final exploreControllerProvider =
    StateNotifierProvider<ExploreController, ExploreState>(
      (ref) => ExploreController(ref),
    );
