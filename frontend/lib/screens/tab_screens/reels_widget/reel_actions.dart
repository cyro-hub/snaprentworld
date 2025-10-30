import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/controllers/reels_controller.dart';
import 'package:snaprent/core/models/enums/reaction.dart';
import 'package:snaprent/core/models/reel_state/reel.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reel_comment_widget/reel_comments.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/rotation_disc.dart';

class ReelActionsWidget extends ConsumerStatefulWidget {
  final Reel reel;
  final VoidCallback onRotationDiscClick;

  const ReelActionsWidget({
    super.key,
    required this.reel,
    required this.onRotationDiscClick,
  });

  @override
  ConsumerState<ReelActionsWidget> createState() => _ReelActionsWidgetState();
}

class _ReelActionsWidgetState extends ConsumerState<ReelActionsWidget> {
  void _showCommentsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black54,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
      ),
      builder: (context) {
        final propertyId = widget.reel.id;
        return ReelCommentsDraggable(propertyId: propertyId ?? "");
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final reelsState = ref.watch(reelControllerProvider);

    final currentReel = reelsState.reels.firstWhere(
      (r) => r.videoUrl == widget.reel.videoUrl,
      orElse: () => widget.reel,
    );

    final String propertyId = currentReel.id ?? '';
    final String videoUrl = currentReel.videoUrl ?? '';

    return Positioned(
      bottom: 100,
      right: 12,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ActionIconWithCount(
            icon: Icons.thumb_up,
            count: currentReel.likeCount,
            color: currentReel.userReaction == ReactionType.LIKE
                ? Colors.yellow
                : Colors.white,
            onPressed: () {
              if (propertyId.isNotEmpty && videoUrl.isNotEmpty) {
                ref
                    .read(reelControllerProvider.notifier)
                    .addReactionToProperty(
                      propertyId: propertyId,
                      reactionType: ReactionType.LIKE,
                    );
              }
            },
          ),

          const SizedBox(height: 16),

          _ActionIconWithCount(
            icon: Icons.thumb_down,
            count: currentReel.dislikeCount,
            color: currentReel.userReaction == ReactionType.DISLIKE
                ? Colors.yellow
                : Colors.white,
            onPressed: () {
              if (propertyId.isNotEmpty && videoUrl.isNotEmpty) {
                ref
                    .read(reelControllerProvider.notifier)
                    .addReactionToProperty(
                      propertyId: propertyId,
                      reactionType: ReactionType.DISLIKE,
                    );
              }
            },
          ),

          const SizedBox(height: 16),

          _ActionIconWithCount(
            icon: Icons.comment,
            count: currentReel.commentCount,
            color: Colors.white,
            onPressed: _showCommentsModal,
          ),

          const SizedBox(height: 16),

          RotatingDisc(
            imageUrl: currentReel.thumbnailUrl ?? '',
            propertyId: propertyId,
            action: widget.onRotationDiscClick,
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              const Icon(Icons.visibility, color: Colors.white, size: 16),
              Text(
                ' ${formatNumber(currentReel.viewCount)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionIconWithCount extends ConsumerWidget {
  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback? onPressed;

  const _ActionIconWithCount({
    required this.icon,
    required this.count,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsetsGeometry.all(8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 2),
            Text(
              formatNumber(count),
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
