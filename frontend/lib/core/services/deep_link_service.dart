import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DeepLinkService {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _sub;
  Uri? _lastHandledLink;
  Timer? _linkDebounceTimer;

  DeepLinkService() {
    _appLinks = AppLinks();
  }

  Future<void> init(GoRouter router) async {
    try {
      final Uri? initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        _handleIncomingLink(initialLink, router);
      }
    } catch (e, _) {}

    _sub = _appLinks.uriLinkStream.listen(
      (uri) => _handleIncomingLink(uri, router),
      onError: (err) => debugPrint('Deep link stream error: $err'),
    );
  }

  void dispose() {
    _sub?.cancel();
    _linkDebounceTimer?.cancel();
  }

  void _handleIncomingLink(Uri uri, GoRouter router) {
    final raw = uri.toString();
    if (raw.isEmpty) return;

    if (_lastHandledLink?.toString() == raw) {
      return;
    }

    _linkDebounceTimer?.cancel();
    _linkDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      final String? location = _buildLocationFromUri(uri);
      if (location == null || location.isEmpty) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          router.go(location);
          _lastHandledLink = uri;
        } finally {}
      });
    });
  }

  String? _buildLocationFromUri(Uri uri) {
    final path = uri.path.toLowerCase();

    switch (path) {
      case '/paypal/success':
        final orderId = uri.queryParameters['orderId'];
        if (orderId == null || orderId.isEmpty) {
          return null;
        }
        return '/paypal/success?orderId=$orderId';

      case '/paypal/cancel':
        final orderId = uri.queryParameters['orderId'];
        return orderId != null && orderId.isNotEmpty
            ? '/paypal/cancel?orderId=$orderId'
            : '/paypal/cancel';

      case '/orders/details':
        final orderId = uri.queryParameters['orderId'];
        return orderId != null && orderId.isNotEmpty
            ? '/orders/details?orderId=$orderId'
            : null;

      default:
        return null;
    }
  }
}

final deepLinkServiceProvider = Provider<DeepLinkService>((ref) {
  final service = DeepLinkService();
  ref.onDispose(() => service.dispose());
  return service;
});
