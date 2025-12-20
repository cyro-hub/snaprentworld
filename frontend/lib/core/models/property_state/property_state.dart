import 'package:snaprent/core/models/property/property.dart';

class PropertyState {
  final Property? property;
  // final List<Map<String, dynamic>>? reviews;
  // final Map<String, dynamic>? reviewMetaData;

  PropertyState({this.property});

  PropertyState copyWith({
    Property? property,
    // List<Map<String, dynamic>>? reviews,
    // Map<String, dynamic>? reviewMetaData,
  }) {
    return PropertyState(
      property: property ?? this.property,
      // reviews: reviews ?? this.reviews,
      // reviewMetaData: reviewMetaData ?? this.reviewMetaData,
    );
  }
}
