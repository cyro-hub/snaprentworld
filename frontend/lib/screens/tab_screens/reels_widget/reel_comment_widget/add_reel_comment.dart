import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/reel_comment_controller.dart';
import 'package:snaprent/core/models/comment_state/comment.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';

class AddReelComment extends ConsumerStatefulWidget {
  final String propertyId;
  final Comment? replyTo;
  final VoidCallback onReplyCleared;

  const AddReelComment({
    super.key,
    required this.propertyId,
    this.replyTo,
    required this.onReplyCleared,
  });

  @override
  ConsumerState<AddReelComment> createState() => _AddReelCommentState();
}

class _AddReelCommentState extends ConsumerState<AddReelComment> {
  final _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _commentController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    String? parentId;
    String? parentUserId = widget.replyTo?.user.id;
    if (widget.replyTo != null) {
      parentId = widget.replyTo!.parentId ?? widget.replyTo!.id;
    }

    await ref
        .read(reelCommentProvider.notifier)
        .addComment(
          widget.propertyId,
          text,
          parentId: parentId,
          parentUserName: widget.replyTo?.user.fullName,
          parentUserId: parentUserId,
        );

    _commentController.clear();
    widget.onReplyCleared();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(reelCommentProvider).isLoading;
    final isButtonEnabled =
        _commentController.text.trim().isNotEmpty && !isLoading;

    final isAuth = ref.watch(authProvider).value?.user != null;

    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        if (widget.replyTo != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.reply, size: 14, color: Colors.blueGrey),
                    const SizedBox(width: 4),

                    Text(
                      '${l10n.replyingTo} ',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),

                    Text(
                      widget.replyTo!.user.fullName,
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                InkWell(
                  onTap: widget.onReplyCleared,
                  child: const Icon(Icons.close, size: 16, color: Colors.blue),
                ),
              ],
            ),
          ),
        if (widget.replyTo != null) const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                enabled: isAuth,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: const Color.fromARGB(38, 238, 238, 238),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 10.0,
                  ),
                  hintText: isAuth ? l10n.comment_hint : l10n.loginToComment,
                  hintStyle: const TextStyle(color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.send, color: Colors.indigo),
              color: isButtonEnabled
                  ? Theme.of(context).primaryColor
                  : Colors.grey,
              onPressed: isButtonEnabled ? _submitComment : null,
            ),
          ],
        ),
      ],
    );
  }
}
