import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/reels_controller.dart';
import 'package:snaprent/l10n/app_localizations.dart';

class ReelsSearchBar extends ConsumerStatefulWidget {
  const ReelsSearchBar({super.key});

  @override
  ConsumerState<ReelsSearchBar> createState() => _ReelsSearchBarState();
}

class _ReelsSearchBarState extends ConsumerState<ReelsSearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reelNotifier = ref.watch(reelControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return Positioned(
      top: 64,
      left: 12,
      right: 12,
      child: TextField(
        controller: _controller,
        style: const TextStyle(color: Color.fromARGB(146, 255, 255, 255)),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l10n.search,
          hintStyle: const TextStyle(color: Color.fromARGB(146, 255, 255, 255)),
          prefixIcon: const Icon(
            Icons.search,
            color: Color.fromARGB(146, 255, 255, 255),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color.fromARGB(139, 255, 255, 255),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color.fromARGB(161, 255, 255, 255),
              width: 2,
            ),
          ),
        ),
        cursorColor: const Color.fromARGB(146, 255, 255, 255),
        onChanged: reelNotifier.setSearchQuery,
        onSubmitted: (query) async {
          await reelNotifier.fetchReels(isInitialLoad: true);

          FocusScope.of(context).unfocus();
        },
      ),
    );
  }
}
