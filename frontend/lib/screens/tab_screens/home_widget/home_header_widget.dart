import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/controllers/home_controller.dart';
import 'package:snaprent/core/extensions.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/screens/tab_screens/home_widget/home_multi_select_property_type_drawer.dart';
import 'package:snaprent/screens/tab_screens/home_widget/home_filter_drawer_widget.dart';
import 'package:snaprent/screens/tab_screens/home_widget/home_profile_drawer_widget.dart';
import 'package:snaprent/screens/tab_screens/home_widget/home_search_drawer_widget.dart';

class HomeHeaderBar extends ConsumerWidget {
  const HomeHeaderBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    final userAsyncData = ref.watch(authProvider);

    final types = ref.watch(
      homeControllerProvider.select((state) => state.types),
    );

    final homeState = ref.watch(homeControllerProvider);

    final filterState = ref.watch(
      homeControllerProvider.select((state) => state.filter),
    );

    final String selectedCity =
        filterState.selectedCity != null && filterState.selectedCity!.isNotEmpty
        ? filterState.selectedCity!
        : l10n.selectCity;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsetsGeometry.only(
          top: 16.0,
          bottom: 8,
          left: 8.0,
          right: 8,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => showFilterDrawer(context, ref),
              child: Row(
                children: [
                  const Icon(Icons.location_on, size: 24, color: Colors.indigo),
                  const SizedBox(width: 4),
                  Text(
                    selectedCity.shorten(maxLength: 12),
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 40,
                    color: Colors.indigo,
                  ),
                ],
              ),
            ),

            Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => showHomeSearchDrawer(context, ref),
                  child: const Icon(
                    Icons.search_outlined,
                    color: Colors.indigo,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 20),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => showMultiSelectTypeDrawer(
                    context,
                    types: homeState.types,
                    selected: homeState.filter.types ?? {},
                  ),
                  child: const Icon(
                    Icons.tune_outlined,
                    color: Colors.indigo,
                    size: 28,
                  ),
                ),

                const SizedBox(width: 20),

                InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: () => showSettingsDrawer(context, ref),
                  child: userAsyncData.when(
                    data: (userState) {
                      final user = userState?.user;
                      if (user != null) {
                        return CircleAvatar(
                          radius: 16,
                          backgroundImage: (user.image?.isNotEmpty == true)
                              ? NetworkImage(user.image as String)
                              : const AssetImage('assets/test/profile_pic.jpg')
                                    as ImageProvider,
                        );
                      }
                      return const Icon(
                        Icons.person,
                        color: Colors.indigo,
                        size: 28,
                      );
                    },
                    loading: () => const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    error: (error, stack) => const Icon(
                      Icons.person,
                      color: Colors.indigo,
                      size: 28,
                    ),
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
