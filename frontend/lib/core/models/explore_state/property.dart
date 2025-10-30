import 'package:snaprent/core/models/enums/property_type.dart';

class LocationDetails {
  final List<double> coordinates;
  final String street;
  final String landmark;

  LocationDetails({
    required this.coordinates,
    required this.street,
    required this.landmark,
  });

  factory LocationDetails.fromJson(Map<String, dynamic> json) {
    return LocationDetails(
      coordinates: (json['coordinates'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      street: json['street'] as String,
      landmark: json['landmark'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'coordinates': coordinates, 'street': street, 'landmark': landmark};
  }
}

class Property {
  final String id;
  final String title;
  final String description;
  final LocationDetails location;
  final PropertyType type;

  Property({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.type,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    PropertyType _parseType(String typeString) {
      try {
        return PropertyType.values.byName(typeString);
      } catch (_) {
        return PropertyType.apartment;
      }
    }

    return Property(
      id: json['_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      location: LocationDetails.fromJson(
        json['location'] as Map<String, dynamic>,
      ),
      type: _parseType(json['type'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'location': location.toJson(),
      'type': type.name,
    };
  }
}
