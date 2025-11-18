import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:snaprent/core/models/explore_state/explore_property_filter.dart';
import 'package:snaprent/core/models/property/property.dart';

class ExploreState {
  final bool isLoading;
  final Set<Marker> propertyMarkers;
  final ExplorePropertyFilter filter;
  final List<Property> properties;

  const ExploreState({
    this.isLoading = false,
    this.propertyMarkers = const {},
    this.filter = const ExplorePropertyFilter(),
    this.properties = const [],
  });

  ExploreState copyWith({
    bool? isLoading,
    Set<Marker>? propertyMarkers,
    ExplorePropertyFilter? filter,
    List<Property>? properties,
  }) {
    return ExploreState(
      isLoading: isLoading ?? this.isLoading,
      propertyMarkers: propertyMarkers ?? this.propertyMarkers,
      filter: filter ?? this.filter,
      properties: properties ?? this.properties,
    );
  }
}
