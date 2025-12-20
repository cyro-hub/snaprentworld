import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:snaprent/core/providers/is_loading_provider.dart';
import 'package:snaprent/screens/loading_screen.dart';
import 'package:snaprent/widgets/custom_bottom_nav_bar.dart';

class AppScaffold extends ConsumerStatefulWidget {
  final Widget child;
  final PreferredSizeWidget? appBar;

  static const _noNav = <String>{
    '/login',
    '/register',
    '/onboarding',
    '/location_gate',
  };

  const AppScaffold({super.key, required this.child, this.appBar});

  @override
  ConsumerState<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends ConsumerState<AppScaffold> {
  bool _showNavBar = true;

  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    final bool showNavBar = !AppScaffold._noNav.any((p) => loc.startsWith(p));

    return NotificationListener<UserScrollNotification>(
      onNotification: (notification) {
        if (notification.direction == ScrollDirection.reverse && _showNavBar) {
          setState(() {
            _showNavBar = false;
          });
        } else if (notification.direction == ScrollDirection.forward &&
            !_showNavBar) {
          setState(() {
            _showNavBar = true;
          });
        }
        return false;
      },
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: false,
        appBar: widget.appBar,
        backgroundColor: Colors.grey.shade50,
        body: SafeArea(
          left: true,
          right: true,
          bottom: false,
          child: Stack(
            children: [
              Positioned.fill(child: SizedBox.expand(child: widget.child)),
              if (showNavBar)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  left: 0,
                  right: 0,
                  bottom: _showNavBar
                      ? 0
                      : -100, // Adjust bottom margin as needed.
                  child: const Directionality(
                    textDirection: TextDirection.ltr, // ✅ prevents flipping
                    child: CustomNavBar(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
