class Location {
  final String type;
  final List<double> coordinates;

  // Basic
  final String? country;
  final String? countryCode;
  final String? city;

  // Region-level fields
  final String? state;
  final String? district;
  final String? area;
  final String? neighborhood;
  final String? block;

  final String? address;

  // Street-level
  final String? street;
  final String? streetNumber;
  final String? building;

  // Extra metadata
  final String? postalCode;
  final String? landmark;
  final String? formattedAddress;
  final String? placeId;
  final String? timezone;
  final double? accuracy;

  Location({
    required this.type,
    required this.coordinates,
    this.country,
    this.countryCode,
    this.city,
    this.state,
    this.district,
    this.area,
    this.neighborhood,
    this.block,
    this.address,
    this.street,
    this.streetNumber,
    this.building,
    this.postalCode,
    this.landmark,
    this.formattedAddress,
    this.placeId,
    this.timezone,
    this.accuracy,
  });

  factory Location.empty() {
    return Location(type: 'Point', coordinates: [0.0, 0.0]);
  }

  factory Location.fromJson(Map<String, dynamic> json) {
    final coords = json['coordinates'];
    return Location(
      type: json['type'] as String? ?? 'Point',
      coordinates: coords is List
          ? coords.map((e) => (e as num).toDouble()).toList()
          : [0.0, 0.0],

      // Basic
      country: json['country'] as String?,
      countryCode: json['countryCode'] as String?,
      city: json['city'] as String?,

      // Region-level
      state: json['state'] as String?,
      district: json['district']?.toString(),
      area: json['area'] as String?,
      neighborhood: json['neighborhood'] as String?,
      block: json['block'] as String?,

      address: json['address'] as String?,

      // Street-level
      street: json['street'] as String?,
      streetNumber: json['streetNumber'] as String?,
      building: json['building'] as String?,

      // Extra metadata
      postalCode: json['postalCode'] as String?,
      landmark: json['landmark'] as String?,
      formattedAddress: json['formattedAddress'] as String?,
      placeId: json['placeId'] as String?,
      timezone: json['timezone'] as String?,
      accuracy: json['accuracy'] != null
          ? (json['accuracy'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'coordinates': coordinates,

      // Basic
      'country': country,
      'countryCode': countryCode,
      'city': city,

      // Region-level
      'state': state,
      'district': district,
      'area': area,
      'neighborhood': neighborhood,
      'block': block,

      'address': address,

      // Street-level
      'street': street,
      'streetNumber': streetNumber,
      'building': building,

      // Extra metadata
      'postalCode': postalCode,
      'landmark': landmark,
      'formattedAddress': formattedAddress,
      'placeId': placeId,
      'timezone': timezone,
      'accuracy': accuracy,
    };
  }

  Location copyWith({
    String? type,
    List<double>? coordinates,
    String? country,
    String? countryCode,
    String? city,
    String? state,
    String? district,
    String? area,
    String? neighborhood,
    String? block,
    String? address,
    String? street,
    String? streetNumber,
    String? building,
    String? postalCode,
    String? landmark,
    String? formattedAddress,
    String? placeId,
    String? timezone,
    double? accuracy,
  }) {
    return Location(
      type: type ?? this.type,
      coordinates: coordinates ?? this.coordinates,
      country: country ?? this.country,
      countryCode: countryCode ?? this.countryCode,
      city: city ?? this.city,
      state: state ?? this.state,
      district: district ?? this.district,
      area: area ?? this.area,
      neighborhood: neighborhood ?? this.neighborhood,
      block: block ?? this.block,
      address: address ?? this.address,
      street: street ?? this.street,
      streetNumber: streetNumber ?? this.streetNumber,
      building: building ?? this.building,
      postalCode: postalCode ?? this.postalCode,
      landmark: landmark ?? this.landmark,
      formattedAddress: formattedAddress ?? this.formattedAddress,
      placeId: placeId ?? this.placeId,
      timezone: timezone ?? this.timezone,
      accuracy: accuracy ?? this.accuracy,
    );
  }
}
