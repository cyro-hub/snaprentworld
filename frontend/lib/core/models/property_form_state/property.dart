class Property {
  final String? id;
  final String? title;
  final String? description;
  final String? type;
  final int? floorLevel;
  final String? size;
  final double? rentAmount;
  final String? currency;
  final String? paymentFrequency;
  final double? securityDeposit;
  final String? country;
  final String? city;
  final String? block;
  final String? street;
  final String? landmark;
  final List<double>? coordinates;
  final List<String>? images;
  final List<String>? videos;
  final Map<String, dynamic>? amenities;
  final Map<String, dynamic>? houseRules;
  final String? agentName;
  final String? phone;
  final String? whatsapp;

  Property({
    this.id,
    this.title,
    this.description,
    this.type,
    int? floorLevel,
    this.size,
    this.rentAmount,
    this.currency,
    String? paymentFrequency,
    this.securityDeposit,
    this.country,
    this.city,
    this.block,
    this.street,
    this.landmark,
    this.coordinates,
    this.images,
    this.videos,
    Map<String, dynamic>? amenities,
    Map<String, dynamic>? houseRules,
    this.agentName,
    this.phone,
    this.whatsapp,
  }) : amenities = (type == "land")
           ? null
           : (amenities ??
                 {
                   'toilet': null,
                   'bathroom': null,
                   'kitchen': null,
                   'furnished': false,
                   'waterAvailable': false,
                   'electricity': false,
                   'meterType': null,
                   'internet': false,
                   'parking': false,
                   'balcony': false,
                   'ceilingFan': false,
                   'tiledFloor': false,
                 }),
       houseRules = (type == "land")
           ? null
           : (houseRules ??
                 {
                   'smokingAllowed': false,
                   'petsAllowed': false,
                   'quietHours': null,
                   'visitorsAllowed': false,
                 }),
       paymentFrequency = (type == "land") ? null : paymentFrequency,
       floorLevel = (type == "land") ? null : floorLevel;

  Property copyWith({
    String? id,
    String? title,
    String? description,
    String? type,
    int? floorLevel,
    String? size,
    double? rentAmount,
    String? currency,
    String? paymentFrequency,
    double? securityDeposit,
    String? country,
    String? city,
    String? block,
    String? street,
    String? landmark,
    List<double>? coordinates,
    List<String>? images,
    List<String>? videos,
    Map<String, dynamic>? amenities,
    Map<String, dynamic>? houseRules,
    String? agentName,
    String? phone,
    String? whatsapp,
  }) {
    return Property(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      floorLevel: floorLevel ?? this.floorLevel,
      size: size ?? this.size,
      rentAmount: rentAmount ?? this.rentAmount,
      currency: currency ?? this.currency,
      paymentFrequency: paymentFrequency ?? this.paymentFrequency,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      country: country ?? this.country,
      city: city ?? this.city,
      block: block ?? this.block,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
      coordinates: coordinates ?? this.coordinates,
      images: images ?? this.images,
      videos: videos ?? this.videos,
      amenities: amenities ?? this.amenities,
      houseRules: houseRules ?? this.houseRules,
      agentName: agentName ?? this.agentName,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
    );
  }

  factory Property.fromMap(Map<String, dynamic> map) {
    final location = map['location'] as Map<String, dynamic>? ?? {};
    final contact = map['contact'] as Map<String, dynamic>? ?? {};
    final type = map['type'] as String?;

    return Property(
      id: map['_id'] as String?,
      title: map['title'] as String?,
      description: map['description'] as String?,
      type: type,
      floorLevel: type == "land"
          ? null
          : (map['floorLevel'] is int ? map['floorLevel'] : null),
      size: map['size'] as String?,
      rentAmount: (map['rentAmount'] as num?)?.toDouble(),
      currency: map['currency'] as String?,
      paymentFrequency: type == "land"
          ? null
          : map['paymentFrequency'] as String?,
      securityDeposit: (map['securityDeposit'] as num?)?.toDouble(),
      country: location['country'] as String?,
      city: location['city'] as String?,
      block: location['block'] as String?,
      street: location['street'] as String?,
      landmark: location['landmark'] as String?,
      coordinates: (location['coordinates'] as List?)
          ?.map((c) => (c as num).toDouble())
          .toList(),
      images: (map['images'] as List?)?.map((i) => i.toString()).toList(),
      videos: (map['videos'] as List?)?.map((v) => v.toString()).toList(),
      amenities: type == "land"
          ? null
          : (map['amenities'] as Map<String, dynamic>? ?? {}),
      houseRules: type == "land"
          ? null
          : (map['houseRules'] as Map<String, dynamic>? ?? {}),
      agentName: contact['agentName'] as String?,
      phone: contact['phone'] as String?,
      whatsapp: contact['whatsapp'] as String?,
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'location': {
        'type': 'Point',
        'coordinates': coordinates,
        'country': country,
        'city': city,
        'block': block,
        'street': street,
        'landmark': landmark,
      },
      'type': type,
      'floorLevel': floorLevel,
      'size': size,
      'rentAmount': rentAmount,
      'currency': currency,
      'paymentFrequency': paymentFrequency,
      'securityDeposit': securityDeposit,
      'images': images,
      'videos': videos,
      'amenities': amenities,
      'houseRules': houseRules,
      'contact': {'phone': phone, 'whatsapp': whatsapp, 'agentName': agentName},
    };
  }
}
