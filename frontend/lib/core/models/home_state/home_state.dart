import 'package:snaprent/core/models/home_state/property.dart';

class HomeState {
  final List<String> cities;
  final List<Property> properties;
  final List<Property> stories;
  final String? searchQuery;
  final String? selectedLocation;
  final String? selectedPropertyType;
  final double? maxRent;
  final String? paymentFrequency;
  final String? toilet;
  final String? bathroom;
  final String? kitchen;
  final bool? waterAvailable;
  final bool? electricity;
  final bool? parking;
  final bool isLoading;
  final bool isFetchingMore;
  final int page;
  final int totalPages;
  final int limit;

  const HomeState({
    this.cities = const [],
    this.properties = const [],
    this.stories = const [],
    this.searchQuery,
    this.selectedLocation,
    this.selectedPropertyType,
    this.maxRent,
    this.paymentFrequency,
    this.toilet,
    this.bathroom,
    this.kitchen,
    this.waterAvailable,
    this.electricity,
    this.parking,
    this.isLoading = false,
    this.isFetchingMore = false,
    this.page = 1,
    this.totalPages = 1,
    this.limit = 10,
  });

  HomeState copyWith({
    List<String>? cities,
    List<Property>? properties,
    List<Property>? stories,
    Object? searchQuery = _unset,
    Object? selectedLocation = _unset,
    Object? selectedPropertyType = _unset,
    Object? maxRent = _unset,
    Object? paymentFrequency = _unset,
    Object? toilet = _unset,
    Object? bathroom = _unset,
    Object? kitchen = _unset,
    Object? waterAvailable = _unset,
    Object? electricity = _unset,
    Object? parking = _unset,
    bool? isLoading,
    bool? isFetchingMore,
    int? page,
    int? totalPages,
    int? limit,
  }) {
    return HomeState(
      cities: cities ?? this.cities,
      properties: properties ?? this.properties,
      stories: stories ?? this.stories,
      searchQuery: searchQuery == _unset
          ? this.searchQuery
          : searchQuery as String?,
      selectedLocation: selectedLocation == _unset
          ? this.selectedLocation
          : selectedLocation as String?,
      selectedPropertyType: selectedPropertyType == _unset
          ? this.selectedPropertyType
          : selectedPropertyType as String?,
      maxRent: maxRent == _unset ? this.maxRent : maxRent as double?,
      paymentFrequency: paymentFrequency == _unset
          ? this.paymentFrequency
          : paymentFrequency as String?,
      toilet: toilet == _unset ? this.toilet : toilet as String?,
      bathroom: bathroom == _unset ? this.bathroom : bathroom as String?,
      kitchen: kitchen == _unset ? this.kitchen : kitchen as String?,
      waterAvailable: waterAvailable == _unset
          ? this.waterAvailable
          : waterAvailable as bool?,
      electricity: electricity == _unset
          ? this.electricity
          : electricity as bool?,
      parking: parking == _unset ? this.parking : parking as bool?,
      isLoading: isLoading ?? this.isLoading,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      limit: limit ?? this.limit,
    );
  }
}

const _unset = Object();
