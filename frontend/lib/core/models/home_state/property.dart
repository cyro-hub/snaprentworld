import '../enums/property_type.dart';

// LocationDetails class (Assumed in a separate file like location_details.dart)
class LocationDetails {
  final String type;
  final List<double> coordinates;
  final String country;
  final String city;
  final String block;
  final String street;
  final String landmark;

  LocationDetails({
    required this.type,
    required this.coordinates,
    required this.country,
    required this.city,
    required this.block,
    required this.street,
    required this.landmark,
  });

  factory LocationDetails.fromJson(Map<String, dynamic> json) {
    return LocationDetails(
      type: json['type'] as String,
      coordinates: (json['coordinates'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      country: json['country'] as String,
      city: json['city'] as String,
      block: json['block'] as String,
      street: json['street'] as String,
      landmark: json['landmark'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'coordinates': coordinates,
      'country': country,
      'city': city,
      'block': block,
      'street': street,
      'landmark': landmark,
    };
  }
}

class Property {
  final String id;
  final String userId;
  final String title;
  final PropertyType type;
  final String? thumbnailUrl;
  final String? description;
  final List<String>? images;
  final List<String>? videos;
  final LocationDetails? location;
  final String? size;
  final int? rentAmount;
  final String? currency;
  final String? paymentFrequency;
  final double? averageRating;
  final DateTime? createdAt;
  final bool? hasViewed;

  Property({
    required this.id,
    required this.userId,
    required this.title,
    required this.type,
    this.thumbnailUrl,
    this.description,
    this.images,
    this.videos,
    this.location,
    this.size,
    this.rentAmount,
    this.currency,
    this.paymentFrequency,
    this.averageRating,
    this.createdAt,
    this.hasViewed,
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
      userId: json['userId'] as String,
      title: json['title'] as String,
      type: _parseType(json['type'] as String),

      // Use null-aware operators and safe casting for optional fields:
      thumbnailUrl: json['thumbnailUrl'] as String?,
      description: json['description'] as String?,

      // List parsing: Use List<dynamic>? to allow null, then map, and default to [] if null
      images:
          (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      videos:
          (json['videos'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],

      // Nested object parsing: Check for null before parsing LocationDetails
      location: json['location'] != null
          ? LocationDetails.fromJson(json['location'] as Map<String, dynamic>)
          : null,

      size: json['size'] as String?,
      rentAmount: json['rentAmount'] as int?,
      currency: json['currency'] as String?,
      paymentFrequency: json['paymentFrequency'] as String?,

      // Use num? for rating and safely convert to double, defaulting to 0.0
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,

      // DateTime parsing: Check for null before parsing
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,

      hasViewed: json['hasViewed'] as bool?,
    );
  }

  // ToJson method remains the same, but should handle nullability on fields if needed
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'images': images,
      'location': location?.toJson(), // Use ?. to safely call toJson()
      'type': type.name,
      'size': size,
      'rentAmount': rentAmount,
      'currency': currency,
      'paymentFrequency': paymentFrequency,
      'averageRating': averageRating,
      'createdAt': createdAt?.toIso8601String(),
      'hasViewed': hasViewed,
    };
  }
}
