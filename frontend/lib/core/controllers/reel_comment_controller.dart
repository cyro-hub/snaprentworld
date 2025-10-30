import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/reels_controller.dart';
import 'package:snaprent/core/models/comment_state/comment.dart';
import 'package:snaprent/core/models/comment_state/comment_pagination_meta.dart';
import 'package:snaprent/core/models/comment_state/comment_state.dart';
import 'package:snaprent/core/models/comment_state/comment_user_meta.dart';
import 'package:snaprent/core/models/enums/reaction.dart';
import 'package:snaprent/core/models/enums/update_type.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/core/services/api_service.dart';

class ReelCommentNotifier extends StateNotifier<CommentState> {
  final Ref _ref;

  ReelCommentNotifier(this._ref) : super(const CommentState());

  Future<void> fetchComments(
    String propertyId, {
    bool isRefresh = false,
  }) async {
    final cachedComments = state.cache[propertyId];

    // 1️⃣ Display cached comments immediately
    if (!isRefresh && cachedComments != null) {
      state = state.copyWith(comments: cachedComments, error: null);
    }

    // 2️⃣ Reset pagination to always fetch
    final bool isSwitchingProperty =
        state.comments.isNotEmpty && !state.cache.containsKey(propertyId);

    if (isSwitchingProperty || isRefresh) {
      state = state.copyWith(comments: [], paginationMeta: null);
    } else {
      state = state.copyWith(paginationMeta: null); // force fetch
    }

    state = state.copyWith(isLoading: true, error: null);

    final userId = _ref.watch(authProvider).value?.user?.id;
    final userIdQuery = userId != null ? {"userId": userId} : {};

    try {
      // 3️⃣ Fetch fresh comments from API
      final response = await _ref.read(apiServiceProvider).get(
        "reels/$propertyId/comments",
        {"page": "1", ...userIdQuery},
      );

      final List<dynamic> rawComments = response['data'] ?? [];
      final List<Comment> newComments = rawComments
          .map((json) => Comment.fromJson(json))
          .toList();

      final PaginationMeta meta = PaginationMeta.fromJson(
        response['meta'] ?? {},
      );

      // 4️⃣ Merge new comments with cached ones if needed
      final List<Comment> updatedComments = newComments;

      // 5️⃣ Update cache
      final updatedCache = {...state.cache};
      updatedCache[propertyId] = updatedComments;

      state = state.copyWith(
        comments: updatedComments,
        paginationMeta: meta,
        cache: updatedCache,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      _ref
          .read(snackbarNotifierProvider.notifier)
          .show("Failed to load comments.", type: SnackbarType.error);

      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  String? _getAncestorRootId(List<Comment> comments, String? targetId) {
    if (targetId == null) return null;

    for (final rootComment in comments) {
      if (rootComment.id == targetId) return rootComment.id;
      for (final level2Reply in rootComment.replies) {
        if (level2Reply.id == targetId) return rootComment.id;
      }
    }
    return null;
  }

  Future<void> addComment(
    String propertyId,
    String text, {
    String? parentId,
    String? parentUserName,
    String? parentUserId,
  }) async {
    final user = _ref.watch(authProvider).value?.user;

    if (user == null) return;

    final rootParentId = parentId != null
        ? _getAncestorRootId(state.comments, parentId)
        : null;

    final insertionTargetId = rootParentId ?? parentId;

    final tempComment = Comment(
      id: 'temp-id-${DateTime.now().microsecondsSinceEpoch}',
      propertyId: propertyId,
      text: text,
      parentId: parentId,
      createdAt: DateTime.now(),
      user: UserMeta(
        fullName: user.fullName,
        image: user.image ?? "",
        id: user.id,
      ),
      parentUser: parentUserName != null
          ? ParentUserMeta(fullName: parentUserName)
          : null,
      meta:
          state.paginationMeta ??
          PaginationMeta(totalComment: 0, page: 1, limit: 10, totalPages: 1),
      replies: [],
    );

    try {
      final updatedOptimistic = insertionTargetId == null
          ? [tempComment, ...state.comments]
          : _updateCommentListRecursive(
              state.comments,
              insertionTargetId,
              tempComment,
              UpdateType.insert,
            );

      state = state.copyWith(comments: updatedOptimistic);

      final response = await _ref.read(apiServiceProvider).post(
        "reels/$propertyId/comments",
        {"text": text, "parentId": parentId, "parentUserId": parentUserId},
      );

      final addedComment = Comment.fromJson(
        response['data'] as Map<String, dynamic>,
      );

      if (!mounted) return;

      state = state.copyWith(
        comments: _replaceOrInsertComment(
          state.comments,
          tempComment.id,
          addedComment,
        ),
      );

      try {
        _ref.read(reelControllerProvider.notifier).state = _ref
            .read(reelControllerProvider.notifier)
            .state
            .updateReelCount(
              reelId: propertyId,
              commentCount: (state.paginationMeta?.totalComment ?? 0) + 1,
            );
      } catch (_) {}

      _ref
          .read(snackbarNotifierProvider.notifier)
          .show("Comment added successfully!", type: SnackbarType.info);
    } catch (e) {
      if (!mounted) return;

      // rollback
      state = state.copyWith(
        comments: _updateCommentListRecursive(
          state.comments,
          tempComment.id,
          tempComment,
          UpdateType.remove,
        ),
        error: e.toString(),
      );

      _ref
          .read(snackbarNotifierProvider.notifier)
          .show("Failed to add comment.", type: SnackbarType.warning);
    }
  }

  List<Comment> _replaceOrInsertComment(
    List<Comment> comments,
    String tempId,
    Comment realComment,
  ) {
    final updated = _updateCommentListRecursive(
      comments,
      tempId,
      realComment,
      UpdateType.replace,
    );

    if (identical(updated, comments)) {
      return [realComment, ...comments];
    }
    return updated;
  }

  List<Comment> _updateCommentListRecursive(
    List<Comment> comments,
    String? targetId,
    Comment payload,
    UpdateType type,
  ) {
    if (type == UpdateType.insert &&
        payload.parentId == null &&
        targetId == null) {
      return [payload, ...comments];
    }

    var changed = false;
    final List<Comment> out = [];

    for (final comment in comments) {
      if (comment.id == targetId) {
        if (type == UpdateType.remove) {
          changed = true;
          continue;
        }
        if (type == UpdateType.replace) {
          out.add(payload);
          changed = true;
          continue;
        }
        if (type == UpdateType.insert && payload.parentId == comment.id) {
          out.add(comment.copyWith(replies: [...comment.replies, payload]));
          changed = true;
          continue;
        }
        out.add(comment);
        continue;
      }

      if (comment.replies.isNotEmpty) {
        final updatedReplies = _updateCommentListRecursive(
          comment.replies,
          targetId,
          payload,
          type,
        );

        if (!identical(updatedReplies, comment.replies)) {
          out.add(comment.copyWith(replies: updatedReplies));
          changed = true;
          continue;
        }
      }

      out.add(comment);
    }

    return changed ? out : comments;
  }

  Future<void> addCommentReaction({
    required Comment comment,
    required ReactionType type,
  }) async {
    final user = _ref.watch(authProvider).value?.user;
    if (user?.id == null) {
      _ref
          .read(snackbarNotifierProvider.notifier)
          .show("You must be logged in to react.", type: SnackbarType.error);
      return;
    }

    final Comment commentBeforeUpdate = comment;
    final Comment optimisticComment = comment.toggleReaction(type);
    final String targetId = comment.id;

    state = state.copyWith(
      comments: _updateCommentListRecursive(
        state.comments,
        targetId,
        optimisticComment,
        UpdateType.replace,
      ),
    );

    try {
      final response = await _ref.read(apiServiceProvider).post(
        "reels/comments/${comment.id}/reactions",
        {"reactionType": type.name},
      );

      final newCounts = response['data'] as Map<String, dynamic>?;

      if (newCounts == null) throw Exception("Server response invalid.");

      final int finalLikeCount = (newCounts['likeCount'] as int?) ?? 0;
      final int finalDislikeCount = (newCounts['dislikeCount'] as int?) ?? 0;
      final String finalReactionString =
          (newCounts['userReaction'] as String?) ?? ReactionType.NONE.name;

      final ReactionType finalUserReaction = ReactionType.values.firstWhere(
        (e) => e.name == finalReactionString,
        orElse: () => ReactionType.NONE,
      );

      final Comment finalCommentPayload = comment.copyWith(
        likeCount: finalLikeCount,
        dislikeCount: finalDislikeCount,
        userReaction: finalUserReaction,
      );

      state = state.copyWith(
        comments: _updateCommentListRecursive(
          state.comments,
          targetId,
          finalCommentPayload,
          UpdateType.replace,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      // rollback
      state = state.copyWith(
        comments: _updateCommentListRecursive(
          state.comments,
          targetId,
          commentBeforeUpdate,
          UpdateType.replace,
        ),
        error: e.toString(),
      );

      _ref
          .read(snackbarNotifierProvider.notifier)
          .show("Failed to update reaction.", type: SnackbarType.error);
    }
  }
}

final reelCommentProvider =
    StateNotifierProvider<ReelCommentNotifier, CommentState>((ref) {
      return ReelCommentNotifier(ref);
    });
