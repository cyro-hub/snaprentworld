import 'package:snaprent/core/models/comment_state/comment.dart';
import 'package:snaprent/core/models/comment_state/comment_pagination_meta.dart';

class CommentState {
  final List<Comment> comments;
  final PaginationMeta? paginationMeta;
  final bool isLoading;
  final String? error;

  final Map<String, List<Comment>> cache;

  const CommentState({
    this.comments = const [],
    this.paginationMeta,
    this.isLoading = false,
    this.error,
    this.cache = const {},
  });

  CommentState copyWith({
    List<Comment>? comments,
    PaginationMeta? paginationMeta,
    bool? isLoading,
    String? error,
    Map<String, List<Comment>>? cache,
  }) {
    return CommentState(
      comments: comments ?? this.comments,
      paginationMeta: paginationMeta ?? this.paginationMeta,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      cache: cache ?? this.cache,
    );
  }
}
