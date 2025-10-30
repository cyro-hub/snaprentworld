import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:snaprent/core/models/explore_state/property.dart';

class ExploreState {
  final bool isLoading;
  final Set<Marker> propertyMarkers;
  final String? selectedPropertyType;
  final String? searchQuery;
  final List<Property> properties;

  ExploreState({
    this.isLoading = false,
    this.propertyMarkers = const {},
    this.selectedPropertyType,
    this.searchQuery,
    this.properties = const [],
  });

  ExploreState copyWith({
    bool? isLoading,
    Set<Marker>? propertyMarkers,
    Object? selectedPropertyType = _unset,
    Object? searchQuery = _unset,
    List<Property>? properties,
  }) {
    return ExploreState(
      isLoading: isLoading ?? this.isLoading,
      propertyMarkers: propertyMarkers ?? this.propertyMarkers,
      selectedPropertyType: selectedPropertyType == _unset
          ? this.selectedPropertyType
          : selectedPropertyType as String?,
      searchQuery: searchQuery == _unset
          ? this.searchQuery
          : searchQuery as String?,
      properties: properties ?? this.properties,
    );
  }
}

const _unset = Object();
