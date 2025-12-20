class Amenities {
  final Essentials? essentials;
  final Facilities? facilities;
  final Features? features;

  Amenities({this.essentials, this.facilities, this.features});

  factory Amenities.fromJson(Map<String, dynamic> json) {
    return Amenities(
      essentials: json['essentials'] != null
          ? Essentials.fromJson(json['essentials'])
          : null,
      facilities: json['facilities'] != null
          ? Facilities.fromJson(json['facilities'])
          : null,
      features: json['features'] != null
          ? Features.fromJson(json['features'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'essentials': essentials?.toJson(),
    'facilities': facilities?.toJson(),
    'features': features?.toJson(),
  };

  Amenities copyWith({
    Essentials? essentials,
    Facilities? facilities,
    Features? features,
  }) {
    return Amenities(
      essentials: essentials ?? this.essentials,
      facilities: facilities ?? this.facilities,
      features: features ?? this.features,
    );
  }
}

class Essentials {
  final bool electricity;
  final bool waterAvailable;
  final String? meterType;
  final bool? internet;

  Essentials({
    required this.electricity,
    required this.waterAvailable,
    this.meterType,
    this.internet,
  });

  factory Essentials.fromJson(Map<String, dynamic> json) => Essentials(
    electricity: json['electricity'] as bool? ?? false,
    waterAvailable: json['waterAvailable'] as bool? ?? false,
    meterType: json['meterType'] as String?,
    internet: json['internet'] as bool?,
  );

  Map<String, dynamic> toJson() => {
    'electricity': electricity,
    'waterAvailable': waterAvailable,
    'meterType': meterType,
    'internet': internet,
  };

  Essentials copyWith({
    bool? electricity,
    bool? waterAvailable,
    String? meterType,
    bool? internet,
  }) {
    return Essentials(
      electricity: electricity ?? this.electricity,
      waterAvailable: waterAvailable ?? this.waterAvailable,
      meterType: meterType ?? this.meterType,
      internet: internet ?? this.internet,
    );
  }
}

class Facilities {
  final String? toilet;
  final String? bathroom;
  final String? kitchen;

  Facilities({this.toilet, this.bathroom, this.kitchen});

  factory Facilities.fromJson(Map<String, dynamic> json) => Facilities(
    toilet: json['toilet'] as String?,
    bathroom: json['bathroom'] as String?,
    kitchen: json['kitchen'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'toilet': toilet,
    'bathroom': bathroom,
    'kitchen': kitchen,
  };

  Facilities copyWith({String? toilet, String? bathroom, String? kitchen}) {
    return Facilities(
      toilet: toilet ?? this.toilet,
      bathroom: bathroom ?? this.bathroom,
      kitchen: kitchen ?? this.kitchen,
    );
  }
}

class Features {
  final bool? furnished;
  final bool? parking;
  final bool? balcony;
  final bool? ceilingFan;
  final bool? tiledFloor;

  Features({
    this.furnished,
    this.parking,
    this.balcony,
    this.ceilingFan,
    this.tiledFloor,
  });

  factory Features.fromJson(Map<String, dynamic> json) => Features(
    furnished: json['furnished'] as bool?,
    parking: json['parking'] as bool?,
    balcony: json['balcony'] as bool?,
    ceilingFan: json['ceilingFan'] as bool?,
    tiledFloor: json['tiledFloor'] as bool?,
  );

  Map<String, dynamic> toJson() => {
    'furnished': furnished,
    'parking': parking,
    'balcony': balcony,
    'ceilingFan': ceilingFan,
    'tiledFloor': tiledFloor,
  };

  Features copyWith({
    bool? furnished,
    bool? parking,
    bool? balcony,
    bool? ceilingFan,
    bool? tiledFloor,
  }) {
    return Features(
      furnished: furnished ?? this.furnished,
      parking: parking ?? this.parking,
      balcony: balcony ?? this.balcony,
      ceilingFan: ceilingFan ?? this.ceilingFan,
      tiledFloor: tiledFloor ?? this.tiledFloor,
    );
  }
}
