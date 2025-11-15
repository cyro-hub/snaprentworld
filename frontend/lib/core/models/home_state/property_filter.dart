class PropertyFilter {
  // 🏷️ Basic property info
  final String? searchQuery;
  final String? selectedCity;
  final String? category; // "rent" or "sale"

  // 🏠 Property type filters (multiple selection supported)
  final List<String>? selectedPropertyTypes;
  final List<String>? selectedSubTypes;

  // 💰 Price and payment
  final double? minRent;
  final double? maxRent;
  final String? currency;
  final String? paymentFrequency; // daily, weekly, monthly, yearly
  final bool? negotiable;

  // 🛏️ Property details
  final int? bedrooms;
  final int? bathrooms;
  final int? livingRooms;
  final int? balconies;
  final int? floorLevel;
  final int? yearBuilt;

  // 🧩 Amenities (boolean switches)
  final bool? waterAvailable;
  final bool? electricity;
  final bool? parking;
  final bool? furnished;
  final bool? internet;
  final bool? airConditioning;
  final bool? balcony;
  final bool? ceilingFan;
  final bool? tiledFloor;
  final String? meterType;

  // 📅 Metadata
  final DateTime? postedAfter;
  final String? sortBy; // newest, oldest, price_asc, price_desc

  const PropertyFilter({
    this.searchQuery,
    this.selectedCity,
    this.category,
    this.selectedPropertyTypes,
    this.selectedSubTypes,
    this.minRent,
    this.maxRent,
    this.currency,
    this.paymentFrequency,
    this.negotiable,
    this.bedrooms,
    this.bathrooms,
    this.livingRooms,
    this.balconies,
    this.floorLevel,
    this.yearBuilt,
    this.waterAvailable,
    this.electricity,
    this.parking,
    this.furnished,
    this.internet,
    this.airConditioning,
    this.balcony,
    this.ceilingFan,
    this.tiledFloor,
    this.meterType,
    this.postedAfter,
    this.sortBy,
  });

  // 🧱 copyWith for immutability
  PropertyFilter copyWith({
    String? searchQuery,
    String? selectedCity,
    String? category,
    List<String>? selectedPropertyTypes,
    List<String>? selectedSubTypes,
    double? minRent,
    double? maxRent,
    String? currency,
    String? paymentFrequency,
    bool? negotiable,
    int? bedrooms,
    int? bathrooms,
    int? livingRooms,
    int? balconies,
    int? floorLevel,
    int? yearBuilt,
    bool? waterAvailable,
    bool? electricity,
    bool? parking,
    bool? furnished,
    bool? internet,
    bool? airConditioning,
    bool? balcony,
    bool? ceilingFan,
    bool? tiledFloor,
    String? meterType,
    DateTime? postedAfter,
    String? sortBy,
  }) {
    return PropertyFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCity: selectedCity ?? this.selectedCity,
      category: category ?? this.category,
      selectedPropertyTypes:
          selectedPropertyTypes ?? this.selectedPropertyTypes,
      selectedSubTypes: selectedSubTypes ?? this.selectedSubTypes,
      minRent: minRent ?? this.minRent,
      maxRent: maxRent ?? this.maxRent,
      currency: currency ?? this.currency,
      paymentFrequency: paymentFrequency ?? this.paymentFrequency,
      negotiable: negotiable ?? this.negotiable,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      livingRooms: livingRooms ?? this.livingRooms,
      balconies: balconies ?? this.balconies,
      floorLevel: floorLevel ?? this.floorLevel,
      yearBuilt: yearBuilt ?? this.yearBuilt,
      waterAvailable: waterAvailable ?? this.waterAvailable,
      electricity: electricity ?? this.electricity,
      parking: parking ?? this.parking,
      furnished: furnished ?? this.furnished,
      internet: internet ?? this.internet,
      airConditioning: airConditioning ?? this.airConditioning,
      balcony: balcony ?? this.balcony,
      ceilingFan: ceilingFan ?? this.ceilingFan,
      tiledFloor: tiledFloor ?? this.tiledFloor,
      meterType: meterType ?? this.meterType,
      postedAfter: postedAfter ?? this.postedAfter,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  // 🔄 Convert filter to JSON-compatible map
  Map<String, dynamic> toMap() {
    return {
      if (searchQuery != null) 'searchQuery': searchQuery,
      if (selectedCity != null) 'selectedCity': selectedCity,
      if (category != null) 'category': category,
      if (selectedPropertyTypes != null && selectedPropertyTypes!.isNotEmpty)
        'selectedPropertyTypes': selectedPropertyTypes,
      if (selectedSubTypes != null && selectedSubTypes!.isNotEmpty)
        'selectedSubTypes': selectedSubTypes,
      if (minRent != null) 'minRent': minRent,
      if (maxRent != null) 'maxRent': maxRent,
      if (currency != null) 'currency': currency,
      if (paymentFrequency != null) 'paymentFrequency': paymentFrequency,
      if (negotiable != null) 'negotiable': negotiable,
      if (bedrooms != null) 'bedrooms': bedrooms,
      if (bathrooms != null) 'bathrooms': bathrooms,
      if (livingRooms != null) 'livingRooms': livingRooms,
      if (balconies != null) 'balconies': balconies,
      if (floorLevel != null) 'floorLevel': floorLevel,
      if (yearBuilt != null) 'yearBuilt': yearBuilt,
      if (waterAvailable != null) 'waterAvailable': waterAvailable,
      if (electricity != null) 'electricity': electricity,
      if (parking != null) 'parking': parking,
      if (furnished != null) 'furnished': furnished,
      if (internet != null) 'internet': internet,
      if (airConditioning != null) 'airConditioning': airConditioning,
      if (balcony != null) 'balcony': balcony,
      if (ceilingFan != null) 'ceilingFan': ceilingFan,
      if (tiledFloor != null) 'tiledFloor': tiledFloor,
      if (meterType != null) 'meterType': meterType,
      if (postedAfter != null) 'postedAfter': postedAfter!.toIso8601String(),
      if (sortBy != null) 'sortBy': sortBy,
    };
  }
}
