import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SnackbarType { success, error, warning, info }

class SnackbarData {
  final String message;
  final SnackbarType type;
  final Duration duration;

  SnackbarData({
    required this.message,
    this.type = SnackbarType.success,
    this.duration = const Duration(seconds: 3),
  });
}

class SnackbarNotifier extends StateNotifier<SnackbarData?> {
  SnackbarNotifier() : super(null);

  void show(
    String message, {
    SnackbarType type = SnackbarType.success,
    Duration? duration,
  }) {
    state = SnackbarData(
      message: message,
      type: type,
      duration: duration ?? const Duration(seconds: 3),
    );

    Future.delayed(duration ?? const Duration(seconds: 3), () => hide());
  }

  void hide() => state = null;
}

final snackbarNotifierProvider =
    StateNotifierProvider<SnackbarNotifier, SnackbarData?>(
      (ref) => SnackbarNotifier(),
    );
