import 'package:snaprent/core/models/property/property.dart';

class PropertyFormState {
  final Property? property;
  final Property? updatingProperty;
  final bool isLoading;

  const PropertyFormState({
    this.property,
    this.updatingProperty,
    this.isLoading = false,
  });

  PropertyFormState copyWith({
    Property? property,
    Property? updatingProperty,
    bool? isLoading,
  }) {
    return PropertyFormState(
      property: property ?? this.property,
      updatingProperty: updatingProperty ?? this.updatingProperty,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  factory PropertyFormState.fromJson(Map<String, dynamic> json) {
    final propertyMap = json['property'] as Map<String, dynamic>?;
    final updatingPropertyMap =
        json['updatingProperty'] as Map<String, dynamic>?;

    return PropertyFormState(
      property: propertyMap != null ? Property.fromJson(propertyMap) : null,
      updatingProperty: updatingPropertyMap != null
          ? Property.fromJson(updatingPropertyMap)
          : null,
      isLoading: json['isLoading'] as bool? ?? false,
    );
  }
}
