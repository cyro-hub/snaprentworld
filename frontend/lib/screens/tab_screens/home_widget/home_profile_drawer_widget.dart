import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:snaprent/core/constant.dart';
import 'package:snaprent/core/controllers/home_controller.dart';
import 'package:snaprent/core/countries.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/core/providers/language_provider.dart';
import 'package:snaprent/core/providers/location_provider.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/widgets/input_widget.dart';

void showSettingsDrawer(BuildContext context, WidgetRef ref) {
  showGeneralDialog(
    context: context,
    barrierLabel: "Settings Drawer",
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.4),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.70,
            height: MediaQuery.of(context).size.height,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(0),
                bottomLeft: Radius.circular(0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const ProfileDrawer(),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, __, child) {
      return SlideTransition(
        position: Tween(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      );
    },
  );
}

class ProfileDrawer extends ConsumerStatefulWidget {
  const ProfileDrawer({super.key});

  @override
  ConsumerState<ProfileDrawer> createState() => _ProfileDrawerState();
}

class _ProfileDrawerState extends ConsumerState<ProfileDrawer> {
  bool notificationsEnabled = true;
  bool darkMode = false;

  final Map<String, String> languageMap = {
    "en": "English",
    "fr": "French",
    "ar": "Arabic",
    "hi": "Hindi",
    "ml": "Malayalam",
    "te": "Telugu",
    "tl": "Tagalog",
  };

  void _logout() {
    ref.read(authProvider.notifier).logout();
    if (context.mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = ref.watch(languageProvider);

    final userAsyncData = ref.watch(authProvider);
    final userLocation = ref.watch(locationProvider);

    final homeNotifier = ref.read(homeControllerProvider.notifier);
    final locationNotifier = ref.read(locationProvider.notifier);

    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.black87),
                  onPressed: () => context.pop(),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: [
                    buildFilterDropdown(
                      l10n.country,
                      DropdownSearch<String>(
                        onChanged: (v) async {
                          if (v != null && v.isNotEmpty) {
                            await locationNotifier
                                .fetchAndSaveLocationByCountry(v);

                            homeNotifier.fetchCities(isNewCountry: false);
                            homeNotifier.fetchProperties(page: 1);
                            homeNotifier.fetchNearbyProperties();
                          }
                        },
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return l10n.selectACountry;
                          }
                          return null;
                        },
                        selectedItem: userLocation.country?.isNotEmpty == true
                            ? userLocation.country
                            : null,
                        items: (filter, infiniteScrollProps) =>
                            countryCodes.map((e) => e["name"]!).toList(),
                        decoratorProps: DropDownDecoratorProps(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Colors.indigo,
                                width: 2,
                              ),
                            ),
                            hintText: l10n.selectACountry,
                          ),
                        ),
                        popupProps: const PopupProps.menu(
                          showSearchBox: true,
                          fit: FlexFit.loose,
                          constraints: BoxConstraints(maxHeight: 300),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    Text(
                      "${l10n.language}",
                      style: const TextStyle(
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: DropdownButtonFormField<String>(
                        value: currentLocale.languageCode,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.grey),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        style: const TextStyle(color: Colors.black87),
                        items: languageMap.entries
                            .map(
                              (entry) => DropdownMenuItem(
                                value: entry.key,
                                child: Text(entry.value),
                              ),
                            )
                            .toList(),
                        onChanged: (newLanguageCode) async {
                          if (newLanguageCode != null) {
                            await ref
                                .read(languageProvider.notifier)
                                .setLanguage(newLanguageCode);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "${l10n.user}",
                      style: const TextStyle(
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () {
                        context.pop();
                        context.push('/profile');
                      },
                      child: userAsyncData.when(
                        data: (userState) {
                          final user = userState?.user;
                          if (user != null) {
                            return buildTextAndWidget(
                              label: shorten(user.fullName, maxLength: 15),
                              trailing: CircleAvatar(
                                radius: 14,
                                backgroundImage:
                                    (user.image?.isNotEmpty == true)
                                    ? NetworkImage(user.image as String)
                                    : const AssetImage(
                                            'assets/test/profile_pic.jpg',
                                          )
                                          as ImageProvider,
                              ),
                            );
                          }
                          return buildTextAndWidget(
                            label: "${l10n.guest}",
                            trailing: const Icon(
                              Icons.person,
                              color: Colors.indigo,
                            ),
                          );
                        },
                        loading: () => buildTextAndWidget(
                          label: "${l10n.loading}",
                          trailing: const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        error: (error, stack) => buildTextAndWidget(
                          label: "${l10n.guest}",
                          trailing: const Icon(
                            Icons.person,
                            color: Colors.indigo,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () {
                        context.pop();
                        context.push('/my_properties');
                      },
                      child: buildTextAndWidget(
                        label: l10n.myProperties,
                        trailing: const Icon(
                          Icons.home_work,
                          color: Colors.indigo,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () {
                        context.pop();
                        context.push('/privacy_policy');
                      },
                      child: buildTextAndWidget(
                        label: "${l10n.privacyPolicies}",
                        trailing: const Icon(
                          Icons.privacy_tip,
                          color: Colors.indigo,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () {
                        context.pop();
                        context.push('/buy_token');
                      },
                      child: buildTextAndWidget(
                        label: l10n.myTokens,
                        trailing: const Icon(
                          Icons.vpn_key,
                          color: Colors.indigo,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 60,
            right: 0,
            child: InkWell(
              onTap: _logout,
              child: Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 4, left: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "${l10n.logout}",
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.deepOrange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.power_settings_new,
                      color: Colors.deepOrange,
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
