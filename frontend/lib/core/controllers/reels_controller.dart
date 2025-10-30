import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/models/enums/reaction.dart';
import 'package:snaprent/core/models/reel_state/reel.dart';
import 'package:snaprent/core/models/reel_state/reel_state.dart';
import 'package:snaprent/core/providers/location_provider.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/core/services/api_service.dart';

final reelControllerProvider = StateNotifierProvider<ReelController, ReelState>(
  (ref) => ReelController(ref),
);

class ReelController extends StateNotifier<ReelState> {
  final Ref _ref;
  Timer? _debounce;

  ReelController(this._ref) : super(const ReelState());

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> fetchReels({bool isInitialLoad = false}) async {
    if (state.isFetchingMore) return;
    if (!isInitialLoad && !state.hasNextPage) return;

    if (isInitialLoad) {
      state = state.copyWith(isLoading: true);
    } else {
      state = state.copyWith(isFetchingMore: true);
    }

    try {
      final country = _ref.read(locationProvider).country;
      final int page = isInitialLoad ? 1 : state.currentPage;

      final response = await _ref.read(apiServiceProvider).get('reels/search', {
        'page': page,
        'country': country,
        'search': state.searchQuery,
      });

      final data = response['data'];
      final List<Reel> newReels = (data is List)
          ? data
                .map((item) => Reel.fromJson(item as Map<String, dynamic>))
                .toList()
          : [];

      final metaRaw = response['meta'];
      final Map<String, dynamic> meta = (metaRaw is Map<String, dynamic>)
          ? metaRaw
          : {};
      final int totalPages = (meta['totalPages'] as int?) ?? 1;
      final int pageFromMeta = (meta['page'] as int?) ?? page;
      final bool newHasNextPage = totalPages > pageFromMeta;

      final bool hasSearch = (state.searchQuery?.isNotEmpty ?? false);

      final List<Reel> updatedReels =
          (isInitialLoad || (hasSearch && page == 1))
          ? newReels
          : [
              ...state.reels,
              ...newReels.where(
                (newReel) =>
                    !state.reels.any((oldReel) => oldReel.id == newReel.id),
              ),
            ];

      state = state.copyWith(
        reels: updatedReels,
        currentPage: page + 1,
        hasNextPage: newHasNextPage,
      );
    } catch (e) {
      _ref
          .read(snackbarNotifierProvider.notifier)
          .show("Failed to load reels.", type: SnackbarType.error);
    } finally {
      state = state.copyWith(isLoading: false, isFetchingMore: false);
    }
  }

  Future<void> addReactionToProperty({
    required String propertyId,
    required ReactionType reactionType,
  }) async {
    try {
      final response = await _ref.read(apiServiceProvider).post(
        'reels/properties/$propertyId/reactions',
        {'reactionType': reactionType.name},
      );

      final newCounts = response['data'] as Map<String, dynamic>?;

      if (newCounts == null) {
        throw Exception("Server did not return updated counts.");
      }

      final int newLikeCount = (newCounts['likeCount'] as int?) ?? 0;
      final int newDislikeCount = (newCounts['dislikeCount'] as int?) ?? 0;
      final String newUserReactionString =
          (newCounts['userReaction'] as String?) ?? 'NONE';

      final ReactionType newUserReaction = ReactionType.values.firstWhere(
        (e) => e.name == newUserReactionString,
        orElse: () => ReactionType.NONE,
      );

      state = state.updateReelCount(
        reelId: propertyId,
        likeCount: newLikeCount,
        dislikeCount: newDislikeCount,
        userReaction: newUserReaction,
      );
    } catch (e) {
      _ref
          .read(snackbarNotifierProvider.notifier)
          .show("Failed: ${e.toString()}", type: SnackbarType.warning);
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(
      searchQuery: query,
      currentPage: 1,
      isFetchingMore: false,
      hasNextPage: true,
    );

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      fetchReels(isInitialLoad: true);
    });
  }
}
