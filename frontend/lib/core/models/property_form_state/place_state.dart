class Place {
  final String? id;
  final String city;
  final double lng;
  final double lat;

  const Place({
    this.id,
    required this.city,
    required this.lng,
    required this.lat,
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['_id'] as String?,
      city: json['city'] as String,
      lng: (json['lng'] is int)
          ? (json['lng'] as int).toDouble()
          : json['lng'] as double,
      lat: (json['lat'] is int)
          ? (json['lat'] as int).toDouble()
          : json['lat'] as double,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'city': city,
    'lng': lng,
    'lat': lat,
  };
}
