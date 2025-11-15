class Location {
  final String type;
  final List<double> coordinates;
  final String country;
  final String city;
  final String block;
  final String street;
  final String landmark;

  Location({
    required this.type,
    required this.coordinates,
    required this.country,
    required this.city,
    required this.block,
    required this.street,
    required this.landmark,
  });

  factory Location.empty() {
    return Location(
      country: '',
      city: '',
      street: '',
      landmark: '',
      block: '',
      type: 'Point',
      coordinates: [0.0, 0.0],
    );
  }

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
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
