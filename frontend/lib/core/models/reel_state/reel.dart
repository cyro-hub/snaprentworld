import 'package:snaprent/core/models/enums/reaction.dart';

class Reel {
  final String? videoUrl;
  final String? id;
  final String? thumbnailUrl;
  final String? title;
  final String? description;
  final String? paymentFrequency;
  final double? rentAmount;
  final String? currency;
  final String? size;

  final ReactionType userReaction;

  final int likeCount;
  final int dislikeCount;
  final double averageRating;
  final int viewCount;
  final int commentCount;

  const Reel({
    this.videoUrl,
    this.id,
    this.thumbnailUrl,
    this.title,
    this.description,
    this.paymentFrequency,
    this.rentAmount,
    this.currency,
    this.size,

    this.userReaction = ReactionType.NONE,

    this.likeCount = 0,
    this.dislikeCount = 0,
    this.averageRating = 0.0,
    this.viewCount = 0,
    this.commentCount = 0,
  });

  factory Reel.fromJson(Map<String, dynamic> json) {
    ReactionType _parseReaction(String? reaction) {
      if (reaction == 'LIKE') return ReactionType.LIKE;
      if (reaction == 'DISLIKE') return ReactionType.DISLIKE;
      return ReactionType.NONE;
    }

    return Reel(
      videoUrl: json['videoUrl'] as String?,
      id: json['_id'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      paymentFrequency: json['paymentFrequency'] as String?,
      rentAmount: json['rentAmount'] is num
          ? (json['rentAmount'] as num).toDouble()
          : null,
      currency: json['currency'] as String?,
      size: json['size'] as String?,

      userReaction: _parseReaction(json['userReaction'] as String?),

      likeCount: json['likeCount'] as int? ?? 0,
      dislikeCount: json['dislikeCount'] as int? ?? 0,
      averageRating: json['averageRating'] is num
          ? (json['averageRating'] as num).toDouble()
          : 0.0,
      viewCount: json['viewCount'] as int? ?? 0,
      commentCount: json['commentCount'] as int? ?? 0,
    );
  }

  Reel copyWith({
    String? videoUrl,
    String? id,
    String? thumbnailUrl,
    String? title,
    String? description,
    String? paymentFrequency,
    double? rentAmount,
    String? currency,
    String? size,

    ReactionType? userReaction,

    int? likeCount,
    int? dislikeCount,
    double? averageRating,
    int? viewCount,
    int? commentCount,
  }) {
    return Reel(
      videoUrl: videoUrl ?? this.videoUrl,
      id: id ?? this.id,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      title: title ?? this.title,
      description: description ?? this.description,
      paymentFrequency: paymentFrequency ?? this.paymentFrequency,
      rentAmount: rentAmount ?? this.rentAmount,
      currency: currency ?? this.currency,
      size: size ?? this.size,

      userReaction: userReaction ?? this.userReaction,

      likeCount: likeCount ?? this.likeCount,
      dislikeCount: dislikeCount ?? this.dislikeCount,
      averageRating: averageRating ?? this.averageRating,
      viewCount: viewCount ?? this.viewCount,
      commentCount: commentCount ?? this.commentCount,
    );
  }
}
