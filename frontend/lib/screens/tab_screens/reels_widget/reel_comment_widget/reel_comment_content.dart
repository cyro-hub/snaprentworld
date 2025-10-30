import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/controllers/reel_comment_controller.dart';
import 'package:snaprent/core/extensions.dart';
import 'package:snaprent/core/models/comment_state/comment.dart';
import 'package:snaprent/core/models/enums/reaction.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:cached_network_image/cached_network_image.dart';

class CommentContent extends StatelessWidget {
  final Comment comment;
  final void Function(Comment) onTap;
  final void Function(Comment) onReply;

  const CommentContent({
    required this.comment,
    required this.onTap,
    required this.onReply,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return InkWell(
      onDoubleTap: () => onTap(comment),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CachedNetworkImage(
              imageUrl: comment.user.image,
              imageBuilder: (context, provider) =>
                  CircleAvatar(radius: 18, backgroundImage: provider),
              placeholder: (context, url) => const CircleAvatar(
                radius: 18,
                backgroundImage: AssetImage('assets/test/profile_pic.jpg'),
              ),
              errorWidget: (_, __, ___) => const CircleAvatar(
                radius: 18,
                backgroundImage: AssetImage('assets/test/profile_pic.jpg'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: comment.user.fullName.shorten(maxLength: 20),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const TextSpan(
                          text: ' → ',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: timeago.format(comment.createdAt),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      children: [
                        if (comment.parentUser?.fullName != null) ...[
                          const TextSpan(
                            text: '@',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blueAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: comment.parentUser!.fullName.shorten(
                              maxLength: 20,
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.blueAccent,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const TextSpan(text: ' '),
                        ],
                        TextSpan(
                          text: comment.text,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CommentReactions(comment),
                      const Spacer(),
                      InkWell(
                        onTap: () => onReply(comment),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.reply_outlined,
                                size: 14,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.reply,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CommentReactions extends ConsumerWidget {
  final Comment comment;
  const CommentReactions(this.comment, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLiked = comment.userReaction == ReactionType.LIKE;
    final isDisliked = comment.userReaction == ReactionType.DISLIKE;

    return Row(
      children: [
        _ActionIconWithCount(
          icon: isLiked ? Icons.thumb_up_alt : Icons.thumb_up_alt_outlined,
          color: isLiked ? Colors.greenAccent : Colors.grey,
          count: comment.likeCount,
          onPressed: () => ref
              .read(reelCommentProvider.notifier)
              .addCommentReaction(comment: comment, type: ReactionType.LIKE),
        ),
        const SizedBox(width: 8),
        _ActionIconWithCount(
          icon: isDisliked
              ? Icons.thumb_down_alt
              : Icons.thumb_down_alt_outlined,
          color: isDisliked ? Colors.redAccent : Colors.grey,
          count: comment.dislikeCount,
          onPressed: () => ref
              .read(reelCommentProvider.notifier)
              .addCommentReaction(comment: comment, type: ReactionType.DISLIKE),
        ),
      ],
    );
  }
}

class _ActionIconWithCount extends StatelessWidget {
  final IconData icon;
  final int? count;
  final VoidCallback? onPressed;
  final Color color;
  final double size=16;

  const _ActionIconWithCount({
    required this.icon,
    this.count,
    this.onPressed,
    this.color = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    final String formattedCount = formatNumber(count as num);

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, size: size, color: color),
            if (formattedCount.isNotEmpty) const SizedBox(width: 4),

            if (formattedCount.isNotEmpty)
              Text(
                formattedCount,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
