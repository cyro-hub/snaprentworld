import 'package:snaprent/core/models/enums/reaction.dart';
import 'package:snaprent/core/models/reel_state/reel.dart';

class ReelState {
  final List<Reel> reels;
  final bool isLoading;
  final String? searchQuery;
  final bool isFetchingMore;
  final int currentPage;
  final bool hasNextPage;

  const ReelState({
    this.reels = const [],
    this.isLoading = false,
    this.searchQuery,
    this.isFetchingMore = false,
    this.currentPage = 1,
    this.hasNextPage = true,
  });

  ReelState copyWith({
    List<Reel>? reels,
    bool? isLoading,
    String? searchQuery,
    bool? isFetchingMore,
    int? currentPage,
    bool? hasNextPage,
  }) {
    return ReelState(
      reels: reels ?? this.reels,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
      currentPage: currentPage ?? this.currentPage,
      hasNextPage: hasNextPage ?? this.hasNextPage,
    );
  }

  ReelState updateReelCount({
    required String reelId,
    int? likeCount,
    int? dislikeCount,
    int? viewCount,
    int? commentCount,
    ReactionType? userReaction,
  }) {
    final index = reels.indexWhere((r) => r.id == reelId);

    if (index == -1) {
      return this;
    }

    final originalReel = reels[index];

    final updatedReel = originalReel.copyWith(
      likeCount: likeCount,
      dislikeCount: dislikeCount,
      viewCount: viewCount,
      commentCount: commentCount,
      userReaction: userReaction,
    );

    final newReels = List<Reel>.from(reels);
    newReels[index] = updatedReel;

    return copyWith(reels: newReels);
  }
}
