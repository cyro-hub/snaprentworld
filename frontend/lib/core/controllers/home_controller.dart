import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaprent/core/models/home_state/home_state.dart';
import 'package:snaprent/core/models/home_state/property_filter.dart';
import 'package:snaprent/core/models/property/property_type.dart';
import 'package:snaprent/core/providers/location_provider.dart';
import 'package:snaprent/core/services/api_service.dart';
import 'dart:convert';

import '../models/property/property.dart';

class HomeController extends StateNotifier<HomeState> {
  final Ref ref;
  Timer? _debounce;

  HomeController(this.ref) : super(const HomeState());

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> init() async {
    await fetchCities();
    await fetchProperties(page: 1);
    await fetchNearbyProperties();
    await fetchTypes();
  }

  Map<String, String> buildQueryParameters({int? page}) {
    final Map<String, String> queryParams = {};
    final userLocation = ref.read(locationProvider);
    final filter = state.filter;

    void addIfNotEmpty(String key, dynamic value) {
      if (value == null) return;

      if (value is String && value.trim().isEmpty) return;

      if (value is bool) {
        queryParams[key] = value.toString();
        return;
      }

      if (value is List && value.isNotEmpty) {
        queryParams[key] = value.join(',');
        return;
      }

      if (value is Set<String> && value.isNotEmpty) {
        queryParams[key] = value.join(',');
        return;
      }

      if (value is num && value == 0) return;

      queryParams[key] = value.toString();
    }

    addIfNotEmpty('search', filter.searchQuery);
    addIfNotEmpty('city', filter.selectedCity ?? userLocation.city);
    addIfNotEmpty('category', filter.category);
    addIfNotEmpty('subTypes', filter.types);
    addIfNotEmpty('minRent', filter.minRent);
    addIfNotEmpty('maxRent', filter.maxRent);
    addIfNotEmpty('currency', filter.currency);
    addIfNotEmpty('paymentFrequency', filter.paymentFrequency);
    addIfNotEmpty('negotiable', filter.negotiable);

    addIfNotEmpty('bedrooms', filter.bedrooms);
    addIfNotEmpty('bathrooms', filter.bathrooms);
    addIfNotEmpty('livingRooms', filter.livingRooms);
    addIfNotEmpty('balconies', filter.balconies);
    addIfNotEmpty('floorLevel', filter.floorLevel);
    addIfNotEmpty('yearBuilt', filter.yearBuilt);

    addIfNotEmpty('waterAvailable', filter.waterAvailable);
    addIfNotEmpty('electricity', filter.electricity);
    addIfNotEmpty('parking', filter.parking);
    addIfNotEmpty('furnished', filter.furnished);
    addIfNotEmpty('internet', filter.internet);
    addIfNotEmpty('airConditioning', filter.airConditioning);
    addIfNotEmpty('balcony', filter.balcony);
    addIfNotEmpty('ceilingFan', filter.ceilingFan);
    addIfNotEmpty('tiledFloor', filter.tiledFloor);
    addIfNotEmpty('meterType', filter.meterType);

    addIfNotEmpty('limit', state.limit);
    addIfNotEmpty('country', userLocation.country);

    addIfNotEmpty("sortBy", filter.sortBy);

    if (page != null) addIfNotEmpty('page', page);

    return queryParams;
  }

  Future<void> fetchCities({bool isNewCountry = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final lastFetch = prefs.getInt('cities_last_fetch') ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    const twoHours = 2 * 60 * 60 * 1000;

    if (isNewCountry) {
      if (prefs.containsKey('cities') && now - lastFetch < twoHours) {
        final cachedCities = prefs.getStringList('cities');
        if (cachedCities != null) {
          state = state.copyWith(cities: cachedCities);
          return;
        }
      }
    }

    try {
      final userLocation = ref.read(locationProvider);
      final data = await ref.read(apiServiceProvider).get('properties/cities', {
        "country": userLocation.country ?? '',
      });
      final newCities = List<String>.from(data["data"]);
      state = state.copyWith(cities: newCities);
      await prefs.setStringList('cities', newCities);
      await prefs.setInt('cities_last_fetch', now);
    } catch (_) {
      state = state.copyWith(cities: []);
    }
  }

  Future<void> fetchProperties({required int page}) async {
    if (page == 1) {
      state = state.copyWith(isLoading: true, properties: []);
    } else {
      state = state.copyWith(isFetchingMore: true);
    }

    try {
      final filters = buildQueryParameters(page: page);
      final data = await ref
          .read(apiServiceProvider)
          .get('properties/search', filters);

      List<dynamic> fetchedJson = [];
      int totalPages = 1;

      if (data is List) {
        fetchedJson = data;
      } else if (data is Map<String, dynamic> && data['data'] is List) {
        fetchedJson = data['data'];
        totalPages = data['meta']?['totalPages'] ?? 1;
      }

      final List<Property> mappedProperties = fetchedJson
          .map((json) => Property.fromJson(json as Map<String, dynamic>))
          .toList();

      if (page == 1) {
        state = state.copyWith(
          properties: mappedProperties,
          page: 1,
          totalPages: totalPages,
        );
      } else {
        state = state.copyWith(
          properties: [...state.properties, ...mappedProperties],
          // properties: [],
          page: page,
        );
      }
    } finally {
      state = state.copyWith(isLoading: false, isFetchingMore: false);
    }
  }

  Future<void> fetchNearbyProperties() async {
    final userLocation = ref.read(locationProvider);
    state = state.copyWith(isLoading: true);

    try {
      final data = await ref.read(apiServiceProvider).get('properties/nearby', {
        "lon": userLocation.longitude,
        "lat": userLocation.latitude,
      });

      List<dynamic> fetchedJson = [];
      if (data is List) {
        fetchedJson = data;
      } else if (data is Map<String, dynamic> && data['data'] is List) {
        fetchedJson = data['data'];
      }

      final List<Property> mappedRecent = fetchedJson
          .map((json) => Property.fromJson(json as Map<String, dynamic>))
          .toList();

      state = state.copyWith(nearbyProperties: mappedRecent);
    } catch (_) {
      state = state.copyWith(nearbyProperties: []);
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> fetchTypes({bool forceRefresh = false}) async {
    state = state.copyWith(isLoading: true);
    final prefs = await SharedPreferences.getInstance();
    final lastFetch = prefs.getInt('types_last_fetch') ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    const twoHours = 2 * 60 * 60 * 1000;

    if (!forceRefresh &&
        prefs.containsKey('types') &&
        now - lastFetch < twoHours) {
      final cachedJsonList = prefs.getStringList('types');
      print(cachedJsonList);

      if (cachedJsonList != null) {
        final cachedTypes = cachedJsonList
            .map(
              (e) =>
                  PropertyType.fromJson(jsonDecode(e) as Map<String, dynamic>),
            )
            .toList();
        state = state.copyWith(types: cachedTypes, isLoading: false);
        return;
      }
    }

    try {
      final data = await ref.read(apiServiceProvider).get('property-types');

      List<dynamic> fetchedJson = [];
      if (data is List) {
        fetchedJson = data;
      } else if (data is Map<String, dynamic> && data['data'] is List) {
        fetchedJson = data['data'];
      }

      final mappedTypes = fetchedJson
          .map((json) => PropertyType.fromJson(json as Map<String, dynamic>))
          .toList();

      state = state.copyWith(types: mappedTypes);

      final stringList = mappedTypes
          .map((e) => jsonEncode(e.toJson()))
          .toList();
      await prefs.setStringList('types', stringList);
      await prefs.setInt('types_last_fetch', now);
    } catch (_) {
      state = state.copyWith(types: []);
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> refreshProperties() async {
    state = state.copyWith(page: 1, properties: []);
    await fetchNearbyProperties();
    await fetchProperties(page: 1);
  }

  Future<void> loadMoreProperties() async {
    if (!state.isFetchingMore &&
        !state.isLoading &&
        state.page < state.totalPages) {
      await fetchProperties(page: state.page + 1);
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(filter: state.filter.copyWith(searchQuery: query));
    _debounceRefresh();
  }

  void setFilters(PropertyFilter filters) {
    state = state.copyWith(filter: filters);
    _debounceRefresh();
  }

  void _debounceRefresh() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      refreshProperties();
    });
  }

  void removePropertyById(String id) {
    state = state.copyWith(
      properties: state.properties.where((p) => p.id != id).toList(),
    );
  }
}

final homeControllerProvider = StateNotifierProvider<HomeController, HomeState>(
  (ref) => HomeController(ref),
);
