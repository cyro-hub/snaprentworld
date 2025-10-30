import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/reel_comment_controller.dart';
import 'package:snaprent/core/models/comment_state/comment.dart';
import 'package:snaprent/core/models/enums/reaction.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reel_comment_widget/add_reel_comment.dart';
import 'package:snaprent/screens/tab_screens/reels_widget/reel_comment_widget/reel_comment_tile.dart';

class ReelCommentsDraggable extends ConsumerStatefulWidget {
  final String propertyId;

  const ReelCommentsDraggable({super.key, required this.propertyId});

  @override
  ConsumerState<ReelCommentsDraggable> createState() =>
      _ReelCommentsDraggableState();
}

class _ReelCommentsDraggableState extends ConsumerState<ReelCommentsDraggable> {
  bool _showHeader = false;
  double _lastScrollOffset = 0.0;
  Comment? _replyToComment;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      _fetchComments();
    });
  }

  Future<void> _fetchComments({bool isRefresh = false}) async {
    await ref
        .read(reelCommentProvider.notifier)
        .fetchComments(widget.propertyId, isRefresh: isRefresh);
  }

  void _handleScroll(ScrollController scrollController) {
    if (scrollController.hasClients) {
      final currentOffset = scrollController.offset;
      final shouldShow =
          currentOffset > _lastScrollOffset && currentOffset > 50;

      if (_showHeader != shouldShow) {
        setState(() {
          _showHeader = shouldShow;
        });
      }
      _lastScrollOffset = currentOffset;
    }
  }

  void _onCommentReply(Comment comment) {
    setState(() {
      _replyToComment = comment;
    });
  }

  void _onCommentTap(Comment comment) {
    ref
        .read(reelCommentProvider.notifier)
        .addCommentReaction(comment: comment, type: ReactionType.LIKE);
  }

  void _onReplyCleared() {
    setState(() {
      _replyToComment = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final commentState = ref.watch(reelCommentProvider);
    final comments = commentState.comments;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: DraggableScrollableSheet(
        expand: false,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        initialChildSize: 0.5,
        builder: (context, scrollController) {
          scrollController.addListener(() => _handleScroll(scrollController));

          return Container(
            decoration: BoxDecoration(
              color: Colors.black38,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6),
              ],
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: comments.isEmpty && commentState.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ListView.builder(
                              controller: scrollController,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              itemCount: comments.length,
                              itemBuilder: (context, index) {
                                final c = comments[index];
                                return Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: CommentTile(
                                    comment: c,
                                    onReply: _onCommentReply,
                                    onTap: _onCommentTap,
                                    depth: 0,
                                  ),
                                );
                              },
                            ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: 8,
                          bottom: 20,
                          left: 8,
                          right: 8,
                        ),
                        child: AddReelComment(
                          replyTo: _replyToComment,
                          onReplyCleared: _onReplyCleared,
                          propertyId: widget.propertyId,
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedOpacity(
                    opacity: _showHeader ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: IgnorePointer(
                      ignoring: !_showHeader,
                      child: Container(
                        height: 50,
                        color: Colors.white,
                        alignment: Alignment.center,
                        child: Text(
                          l10n.stickyHeader,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
