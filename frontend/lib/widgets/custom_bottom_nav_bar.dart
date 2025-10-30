import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:snaprent/core/routes_config/go_router.dart';
import 'package:snaprent/l10n/app_localizations.dart';

class CustomNavBar extends ConsumerStatefulWidget {
  const CustomNavBar({super.key});

  @override
  ConsumerState<CustomNavBar> createState() => _CustomNavBarState();
}

class _CustomNavBarState extends ConsumerState<CustomNavBar> {
  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final l10n = AppLocalizations.of(context)!;
    final router = ref.watch(goRouterProvider);

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: const Color.fromARGB(207, 255, 255, 255),
      elevation: 0,
      currentIndex: _getIndex(location),
      selectedItemColor: Colors.indigo,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      selectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Colors.indigo,
      ),
      unselectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w500,
        color: Colors.grey,
      ),
      onTap: (index) {
        switch (index) {
          case 0:
            router.push("/home");
            break;
          case 1:
            router.push("/explore");
            break;
          case 2:
            router.push("/add_property");
            break;
          case 3:
            router.push("/reels");
            break;
          case 4:
            router.push("/favourite");
            break;
        }
      },
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.home), label: l10n.home),
        BottomNavigationBarItem(
          icon: const Icon(Icons.explore),
          label: l10n.explore,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.add_box),
          label: l10n.add,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.video_collection),
          label: l10n.reels,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.favorite),
          label: l10n.favourite,
        ),
      ],
    );
  }

  int _getIndex(String location) {
    if (location.startsWith("/explore")) return 1;
    if (location.startsWith("/add_property")) return 2;
    if (location.startsWith("/reels")) return 3;
    if (location.startsWith("/favourite")) return 4;
    return 0; // home
  }
}
