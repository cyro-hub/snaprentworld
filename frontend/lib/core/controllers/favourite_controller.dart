import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:snaprent/core/models/favourite_state.dart';
import 'package:snaprent/core/services/api_service.dart';

class FavouriteController extends StateNotifier<FavouriteState> {
  final Ref ref;

  FavouriteController(this.ref) : super(FavouriteState());

  Future<void>? _currentLoadingFuture;

  Future<void> loadFavorites() async {
    if (_currentLoadingFuture != null) {
      return _currentLoadingFuture!;
    }

    _currentLoadingFuture = _performLoadFavorites();

    await _currentLoadingFuture;

    _currentLoadingFuture = null;
  }

  Future<void> _performLoadFavorites() async {
    state = state.copyWith(isLoading: true);
    final prefs = await SharedPreferences.getInstance();
    final favIds = prefs.getStringList('favoriteProperties') ?? [];

    if (favIds.isEmpty) {
      if (mounted) {
        state = state.copyWith(favouriteProperties: [], isLoading: false);
      }
      return;
    }

    try {
      final data = await ref.read(apiServiceProvider).post(
        'properties/favourite',
        {'favIds': favIds},
      );

      if (mounted) {
        final fetchedProperties = List<Map<String, dynamic>>.from(data["data"]);
        state = state.copyWith(
          favouriteProperties: fetchedProperties,
          isLoading: false,
        );
      }
    } catch (_) {
      if (mounted) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  Future<void> toggleFavorite(String propertyId) async {
    final prefs = await SharedPreferences.getInstance();
    final favList = prefs.getStringList('favoriteProperties') ?? [];

    if (favList.contains(propertyId)) {
      favList.remove(propertyId);
    }

    await prefs.setStringList('favoriteProperties', favList);

    state = state.copyWith(
      favouriteProperties: state.favouriteProperties
          .where((prop) => prop["_id"] != propertyId)
          .toList(),
    );
  }
}

final favouriteControllerProvider =
    StateNotifierProvider<FavouriteController, FavouriteState>(
      (ref) => FavouriteController(ref),
    );
