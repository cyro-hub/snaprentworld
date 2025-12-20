import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:snaprent/core/providers/is_loading_provider.dart';
import 'package:snaprent/core/services/deep_link_service.dart';
import 'package:snaprent/l10n/app_localizations.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/core/providers/language_provider.dart';
import 'package:snaprent/core/routes_config/go_router.dart';
import 'package:snaprent/core/services/api_service.dart';
import 'package:snaprent/core/themes.dart';
import 'package:snaprent/screens/loading_screen.dart';
import 'package:snaprent/widgets/snack_bar.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

final GlobalKey<ScaffoldMessengerState> snackbarKey =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final bool available = await InAppPurchase.instance.isAvailable();
  if (!available) {
    print("In-app purchases not available");
  }

  await MobileAds.instance.initialize();

  await dotenv.load(fileName: ".env");

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  final prefs = await SharedPreferences.getInstance();
  const secureStorage = FlutterSecureStorage();

  runApp(
    ProviderScope(
      overrides: [
        languageProvider.overrideWith((ref) => LanguageNotifier(prefs)),
        secureStorageProvider.overrideWithValue(secureStorage),
        refreshTokenFnProvider.overrideWithValue(ApiService.refreshTokenFn),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      ref.read(authProvider.notifier).loadFromStorage();
    });
    final router = ref.read(goRouterProvider);
    final deepLinkService = ref.read(deepLinkServiceProvider);
    deepLinkService.init(router);
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(languageProvider);
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      routerConfig: router,
      scaffoldMessengerKey: snackbarKey,
      debugShowCheckedModeBanner: false,
      title: 'SnapRent',
      theme: lightTheme,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      locale: locale,
      builder: (context, child) {
        return Overlay(
          key: SnackbarOverlay.key,
          initialEntries: [
            OverlayEntry(
              builder: (_) {
                final isLoading = ref.watch(globalLoadingProvider);

                return Stack(
                  children: [
                    child!,
                    if (isLoading) const LoadingOverlay(),
                    const SnackbarListener(),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}
