import 'package:flutter/material.dart';
import 'package:snaprent/core/models/comment_state/comment.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reel_comment_widget/reel_comment_content.dart';

const int _maxVisibleDepth = 1;

class CommentTile extends StatefulWidget {
  final Comment comment;
  final void Function(Comment) onTap;
  final void Function(Comment) onReply;
  final int depth;

  const CommentTile({
    required this.comment,
    required this.onTap,
    required this.onReply,
    this.depth = 0,
    super.key,
  });

  @override
  State<CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends State<CommentTile>
    with AutomaticKeepAliveClientMixin {
  bool _isExpanded = false;

  @override
  bool get wantKeepAlive => true;

  void _toggleExpansion() {
    setState(() {
      _isExpanded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final comment = widget.comment;

    final bool shouldLimitReplies =
        widget.depth < _maxVisibleDepth && !_isExpanded;

    final List<Comment> visibleReplies = shouldLimitReplies
        ? comment.replies.take(_maxVisibleDepth).toList()
        : comment.replies;

    final int totalReplies = comment.replies.length;
    final int currentlyRenderedReplies = visibleReplies.length;

    final bool shouldShowViewMore =
        widget.depth == _maxVisibleDepth - 1 &&
        !_isExpanded &&
        totalReplies > currentlyRenderedReplies;

    return Padding(
      padding: EdgeInsets.only(left: widget.depth * 32.0, top: 4, bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.only(top: 8, right: 8, left: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommentContent(
                  comment: comment,
                  onReply: widget.onReply,
                  onTap: widget.onTap,
                ),

                if (comment.replies.isNotEmpty)
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: visibleReplies.length,
                    itemBuilder: (context, index) {
                      final reply = visibleReplies[index];
                      return CommentTile(
                        comment: reply,
                        onTap: widget.onTap,
                        onReply: widget.onReply,
                        depth: widget.depth + 1,
                      );
                    },
                  ),

                if (shouldShowViewMore)
                  _ViewMoreReplies(
                    unseenCount: totalReplies - currentlyRenderedReplies,
                    onTap: _toggleExpansion,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ViewMoreReplies extends StatelessWidget {
  final int unseenCount;
  final VoidCallback onTap;

  const _ViewMoreReplies({required this.unseenCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(left: 32.0, bottom: 4),
      child: InkWell(
        onTap: onTap,
        child: Text(
          '— ${l10n.view} $unseenCount ${l10n.moreReplies}',
          style: TextStyle(
            fontSize: 12,
            color: Colors.blueGrey[300],
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
