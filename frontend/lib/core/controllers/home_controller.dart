import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaprent/core/models/home_state/home_state.dart';
import 'package:snaprent/core/models/home_state/property.dart';
import 'package:snaprent/core/providers/location_provider.dart';
import 'package:snaprent/core/services/api_service.dart';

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
  }

  Map<String, String> buildQueryParameters({int? page}) {
    final Map<String, String> queryParams = {};
    final userLocation = ref.read(locationProvider);

    void addIfNotEmpty(String key, dynamic value) {
      if (value == null) return;
      if (value is String && value.trim().isEmpty) return;
      if (value is bool) {
        if (!value) return;
        queryParams[key] = value.toString();
        return;
      }
      if (value is double) {
        if (value == 0) return;
        queryParams[key] = value.toInt().toString();
        return;
      }
      queryParams[key] = value.toString();
    }

    addIfNotEmpty('location', state.selectedLocation ?? userLocation.city);
    addIfNotEmpty('search', state.searchQuery);
    addIfNotEmpty('type', state.selectedPropertyType);
    addIfNotEmpty('maxRent', state.maxRent);
    addIfNotEmpty('paymentFrequency', state.paymentFrequency);
    addIfNotEmpty('toilet', state.toilet);
    addIfNotEmpty('bathroom', state.bathroom);
    addIfNotEmpty('kitchen', state.kitchen);
    addIfNotEmpty('waterAvailable', state.waterAvailable);
    addIfNotEmpty('electricity', state.electricity);
    addIfNotEmpty('parking', state.parking);
    addIfNotEmpty('limit', state.limit);
    addIfNotEmpty('country', userLocation.country);
    if (page != null) addIfNotEmpty('page', page);

    return queryParams;
  }

  Future<void> fetchCities() async {
    final prefs = await SharedPreferences.getInstance();

    final lastFetch = prefs.getInt('cities_last_fetch') ?? 0;

    final now = DateTime.now().millisecondsSinceEpoch;

    // const twoHours = 2 * 60 * 60 * 1000;
    const twoHours = 1000;

    if (prefs.containsKey('cities') && now - lastFetch < twoHours) {
      final cachedCities = prefs.getStringList('cities');

      if (cachedCities != null) {
        state = state.copyWith(cities: cachedCities);
        return;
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
    } catch (e) {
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

    final lat = userLocation.latitude;
    final lon = userLocation.longitude;

    try {
      final data = await ref.read(apiServiceProvider).get('properties/nearby', {
        "lon": lon,
        "lat": lat,
      });

      List<dynamic> fetchedJson = [];

      if (data is List) {
        fetchedJson = data;
      } else if (data is Map<String, dynamic> && data['data'] is List) {
        fetchedJson = data['data'];
      }

      final List<Property> mappedStories = fetchedJson
          .map((json) => Property.fromJson(json as Map<String, dynamic>))
          .toList();

      state = state.copyWith(stories: mappedStories);
    } catch (e) {
      state = state.copyWith(stories: []);
    } finally {
      state = state.copyWith(isLoading: false); // Stop loading when done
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
    state = state.copyWith(searchQuery: query);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      refreshProperties();
    });
  }

  void setSelectedPropertyType(String? type) {
    state = state.copyWith(selectedPropertyType: type);

    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 600), () {
      refreshProperties();
    });
  }

  void setFilters(Map<String, dynamic> filters) {
    state = state.copyWith(
      selectedLocation: filters['selectedLocation'],
      maxRent: filters['maxRent'],
      paymentFrequency: filters['paymentFrequency'],
      toilet: filters['toilet'],
      selectedPropertyType: filters['selectedPropertyType'],
      bathroom: filters['bathroom'],
      kitchen: filters['kitchen'],
      waterAvailable: filters['waterAvailable'],
      electricity: filters['electricity'],
      parking: filters['parking'],
    );

    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 600), () {
      refreshProperties();
    });
  }
}

final homeControllerProvider = StateNotifierProvider<HomeController, HomeState>(
  (ref) => HomeController(ref),
);
