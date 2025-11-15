import 'package:snaprent/core/models/home_state/property_filter.dart';
import 'package:snaprent/core/models/property/property.dart';

class HomeState {
  final List<String> cities;
  final List<Property> properties;
  final List<Property> nearbyProperties;
  final PropertyFilter filter;
  final bool isLoading;
  final bool isFetchingMore;
  final int page;
  final int totalPages;
  final int limit;

  const HomeState({
    this.cities = const [],
    this.properties = const [],
    this.nearbyProperties = const [],
    this.filter = const PropertyFilter(),
    this.isLoading = false,
    this.isFetchingMore = false,
    this.page = 1,
    this.totalPages = 1,
    this.limit = 10,
  });

  HomeState copyWith({
    List<String>? cities,
    List<Property>? properties,
    List<Property>? nearbyProperties,
    PropertyFilter? filter,
    bool? isLoading,
    bool? isFetchingMore,
    int? page,
    int? totalPages,
    int? limit,
  }) {
    return HomeState(
      cities: cities ?? this.cities,
      properties: properties ?? this.properties,
      nearbyProperties: nearbyProperties ?? this.nearbyProperties,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      limit: limit ?? this.limit,
    );
  }
}
