import 'package:snaprent/core/models/comment_state/comment_pagination_meta.dart';
import 'package:snaprent/core/models/comment_state/comment_user_meta.dart';
import 'package:snaprent/core/models/enums/reaction.dart';
import 'package:timeago/timeago.dart' as timeago;

class Comment {
  final String id;
  final String propertyId;
  final String text;
  final String? parentId;
  final DateTime createdAt;
  final UserMeta user;
  final ParentUserMeta? parentUser;
  final PaginationMeta? meta;
  final List<Comment> replies;

  final int likeCount;
  final int dislikeCount;
  final ReactionType userReaction;

  Comment({
    required this.id,
    required this.propertyId,
    required this.text,
    this.parentId,
    required this.createdAt,
    required this.user,
    this.parentUser,
    this.meta,
    this.replies = const [],
    this.likeCount = 0,
    this.dislikeCount = 0,
    this.userReaction = ReactionType.NONE,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    List<Comment> parsedReplies = [];
    if (json['replies'] != null && json['replies'] is List) {
      parsedReplies = (json['replies'] as List)
          .map((r) => Comment.fromJson(r as Map<String, dynamic>))
          .toList();
    }

    final userJson = json['user'] as Map<String, dynamic>?;
    final parentUserJson = json['parentUser'] as Map<String, dynamic>?;
    final metaJson = json['meta'] as Map<String, dynamic>?;

    ReactionType parseReactionType(String? reaction) {
      if (reaction == 'LIKE') return ReactionType.LIKE;
      if (reaction == 'DISLIKE') return ReactionType.DISLIKE;
      return ReactionType.NONE;
    }

    return Comment(
      id: json['_id'] ?? '',
      propertyId: json['propertyId'] ?? '',
      text: json['text'] ?? '',
      parentId: json['parentId'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),

      user: userJson != null
          ? UserMeta.fromJson(userJson)
          : UserMeta(fullName: 'Anonymous', image: '', id: null),

      parentUser: parentUserJson != null
          ? ParentUserMeta.fromJson(parentUserJson)
          : null,

      meta: metaJson != null ? PaginationMeta.fromJson(metaJson) : null,
      replies: parsedReplies,

      likeCount: json['likeCount'] is int ? json['likeCount'] : 0,
      dislikeCount: json['dislikeCount'] is int ? json['dislikeCount'] : 0,
      userReaction: parseReactionType(json['userReaction'] as String?),
    );
  }

  String get timeFromNow {
    return timeago.format(createdAt);
  }

  Comment toggleReaction(ReactionType type) {
    if (userReaction == type) {
      return copyWith(userReaction: ReactionType.NONE);
    }
    return copyWith(userReaction: type);
  }

  Comment copyWith({
    String? id,
    String? propertyId,
    String? text,
    String? parentId,
    DateTime? createdAt,
    UserMeta? user,
    ParentUserMeta? parentUser,
    PaginationMeta? meta,
    List<Comment>? replies,
    int? likeCount,
    int? dislikeCount,
    ReactionType? userReaction,
  }) {
    return Comment(
      id: id ?? this.id,
      propertyId: propertyId ?? this.propertyId,
      text: text ?? this.text,
      parentId: parentId ?? this.parentId,
      createdAt: createdAt ?? this.createdAt,
      user: user ?? this.user,
      parentUser: parentUser ?? this.parentUser,
      meta: meta ?? this.meta,
      replies: replies ?? this.replies,
      likeCount: likeCount ?? this.likeCount,
      dislikeCount: dislikeCount ?? this.dislikeCount,
      userReaction: userReaction ?? this.userReaction,
    );
  }
}
