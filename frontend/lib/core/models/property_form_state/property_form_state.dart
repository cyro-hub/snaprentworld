import 'package:snaprent/core/models/property_form_state/place_state.dart';
import 'package:snaprent/core/models/property_form_state/property.dart';

class PropertyFormState {
  final List<Place>? places;
  final Property? property;
  final bool isLoading;

  const PropertyFormState({this.places, this.property, this.isLoading = false});

  PropertyFormState copyWith({
    List<Place>? places,
    Property? property,
    bool? isLoading,
  }) {
    return PropertyFormState(
      places: places ?? this.places,
      property: property ?? this.property,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  factory PropertyFormState.fromJson(Map<String, dynamic> json) {
    final placeList = json['places'] as List<dynamic>?;
    final propertyMap = json['property'] as Map<String, dynamic>?;

    return PropertyFormState(
      places: (placeList != null
          ? placeList.map((p) => Place.fromJson(p)).toList()
          : null),
      property: propertyMap != null ? Property.fromMap(propertyMap) : null,
    );
  }
}
