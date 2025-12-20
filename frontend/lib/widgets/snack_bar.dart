import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';

class SnackbarOverlay {
  static final _overlayKey = GlobalKey<OverlayState>();

  static void show({
    required String message,
    required Color background,
    Duration duration = const Duration(seconds: 5),
  }) {
    final overlay = _overlayKey.currentState;
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 50,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(entry);
    Future.delayed(duration, () => entry.remove());
  }

  static GlobalKey<OverlayState> get key => _overlayKey;
}

class SnackbarListener extends ConsumerWidget {
  const SnackbarListener({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<SnackbarData?>(snackbarNotifierProvider, (previous, next) {
      if (next != null) {
        Color bgColor;
        switch (next.type) {
          case SnackbarType.success:
            bgColor = Colors.green;
            break;
          case SnackbarType.error:
            bgColor = Colors.red;
            break;
          case SnackbarType.warning:
            bgColor = Colors.orange;
            break;
          case SnackbarType.info:
            bgColor = Colors.blue;
            break;
        }

        SnackbarOverlay.show(
          message: next.message,
          background: bgColor,
          duration: next.duration,
        );
      }
    });

    return const SizedBox.shrink();
  }
}
