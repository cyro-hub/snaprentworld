class PropertyFilter {
  final String? searchQuery;
  final String? selectedCity;
  final String? category;

  final Set<String>? types;

  final double? minRent;
  final double? maxRent;
  final String? currency;
  final String? paymentFrequency; // daily, weekly, monthly, yearly
  final bool? negotiable;

  final int? bedrooms;
  final int? bathrooms;
  final int? livingRooms;
  final int? balconies;
  final int? floorLevel;
  final int? yearBuilt;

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

  final DateTime? postedAfter;
  final String? sortBy; // newest, oldest, price_asc, price_desc

  static const _unset = Object();

  const PropertyFilter({
    this.searchQuery,
    this.selectedCity,
    this.category,
    this.types,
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

  PropertyFilter copyWith({
    Object? searchQuery = _unset,
    Object? selectedCity = _unset,
    Object? category = _unset,
    Object? types = _unset,
    Object? minRent = _unset,
    Object? maxRent = _unset,
    Object? currency = _unset,
    Object? paymentFrequency = _unset,
    Object? negotiable = _unset,
    Object? bedrooms = _unset,
    Object? bathrooms = _unset,
    Object? livingRooms = _unset,
    Object? balconies = _unset,
    Object? floorLevel = _unset,
    Object? yearBuilt = _unset,
    Object? waterAvailable = _unset,
    Object? electricity = _unset,
    Object? parking = _unset,
    Object? furnished = _unset,
    Object? internet = _unset,
    Object? airConditioning = _unset,
    Object? balcony = _unset,
    Object? ceilingFan = _unset,
    Object? tiledFloor = _unset,
    Object? meterType = _unset,
    Object? postedAfter = _unset,
    Object? sortBy = _unset,
  }) {
    return PropertyFilter(
      searchQuery: searchQuery == _unset
          ? this.searchQuery
          : searchQuery as String?,
      selectedCity: selectedCity == _unset
          ? this.selectedCity
          : selectedCity as String?,
      category: category == _unset ? this.category : category as String?,
      types: types == _unset ? this.types : types as Set<String>?,
      minRent: minRent == _unset ? this.minRent : (minRent as num?)?.toDouble(),
      maxRent: maxRent == _unset ? this.maxRent : (maxRent as num?)?.toDouble(),
      currency: currency == _unset ? this.currency : currency as String?,
      paymentFrequency: paymentFrequency == _unset
          ? this.paymentFrequency
          : paymentFrequency as String?,
      negotiable: negotiable == _unset ? this.negotiable : negotiable as bool?,
      bedrooms: bedrooms == _unset ? this.bedrooms : bedrooms as int?,
      bathrooms: bathrooms == _unset ? this.bathrooms : bathrooms as int?,
      livingRooms: livingRooms == _unset
          ? this.livingRooms
          : livingRooms as int?,
      balconies: balconies == _unset ? this.balconies : balconies as int?,
      floorLevel: floorLevel == _unset ? this.floorLevel : floorLevel as int?,
      yearBuilt: yearBuilt == _unset ? this.yearBuilt : yearBuilt as int?,
      waterAvailable: waterAvailable == _unset
          ? this.waterAvailable
          : waterAvailable as bool?,
      electricity: electricity == _unset
          ? this.electricity
          : electricity as bool?,
      parking: parking == _unset ? this.parking : parking as bool?,
      furnished: furnished == _unset ? this.furnished : furnished as bool?,
      internet: internet == _unset ? this.internet : internet as bool?,
      airConditioning: airConditioning == _unset
          ? this.airConditioning
          : airConditioning as bool?,
      balcony: balcony == _unset ? this.balcony : balcony as bool?,
      ceilingFan: ceilingFan == _unset ? this.ceilingFan : ceilingFan as bool?,
      tiledFloor: tiledFloor == _unset ? this.tiledFloor : tiledFloor as bool?,
      meterType: meterType == _unset ? this.meterType : meterType as String?,
      postedAfter: postedAfter == _unset
          ? this.postedAfter
          : postedAfter as DateTime?,
      sortBy: sortBy == _unset ? this.sortBy : sortBy as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (searchQuery != null) 'searchQuery': searchQuery,
      if (selectedCity != null) 'selectedCity': selectedCity,
      if (category != null) 'category': category,
      if (types != null && types!.isNotEmpty) 'types': types,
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
