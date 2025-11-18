import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/explore_controller.dart';
import 'package:snaprent/core/controllers/home_controller.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/screens/tab_screens/explore_widget/explore_filter_widger.dart';
import 'package:snaprent/screens/tab_screens/explore_widget/explore_search_widget.dart';
import 'package:snaprent/screens/tab_screens/home_widget/home_profile_drawer_widget.dart';

class ExploreHeaderBar extends ConsumerWidget {
  final Function(String) onMarkerTap;

  const ExploreHeaderBar({super.key, required this.onMarkerTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsyncData = ref.watch(authProvider);
    final homeState = ref.watch(homeControllerProvider);
    final filterState = ref.watch(
      exploreControllerProvider.select((state) => state.filter),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        margin: const EdgeInsets.only(top: 44, left: 8, right: 8),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.35),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  const Icon(Icons.explore, size: 20, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    filterState.proximity >= 1000
                        ? '${(filterState.proximity / 1000).toStringAsFixed(1)} km'
                        : '${filterState.proximity.toStringAsFixed(0)} m',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),

            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => showMultiSelectTypeDrawer(
                    context,
                    types: homeState.types,
                    selected: filterState.types ?? {},
                    onMarkerTap: onMarkerTap,
                  ),
                  child: const Icon(
                    Icons.tune_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 20),

                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => showExploreSearchDrawer(
                    context,
                    ref,
                    onMarkerTap: onMarkerTap,
                  ),
                  child: const Icon(
                    Icons.search_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 20),

                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => showSettingsDrawer(context, ref),
                  child: userAsyncData.when(
                    data: (userState) {
                      final user = userState?.user;
                      if (user != null) {
                        return CircleAvatar(
                          radius: 16,
                          backgroundImage: (user.image?.isNotEmpty == true)
                              ? NetworkImage(user.image!)
                              : const AssetImage('assets/test/profile_pic.jpg')
                                    as ImageProvider,
                        );
                      }
                      return const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 32,
                      );
                    },
                    loading: () => const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    error: (error, stack) =>
                        const Icon(Icons.person, color: Colors.white, size: 32),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
