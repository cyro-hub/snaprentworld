import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/core/providers/location_provider.dart';
import 'package:snaprent/core/providers/onboarding_provider.dart';
import 'package:snaprent/screens/Screen_not_found.dart';
import 'package:snaprent/screens/auth/login_screen.dart';
import 'package:snaprent/screens/auth/register_screen.dart';
import 'package:snaprent/screens/location_gate.dart';
import 'package:snaprent/screens/onboarding_screen.dart';
import 'package:snaprent/screens/splash_screen.dart';
import 'package:snaprent/screens/tab_screens/add_property_screen.dart';
import 'package:snaprent/screens/property_screens/property_screen.dart';
// import 'package:snaprent/screens/property_screens/update_property_media.dart';
// import 'package:snaprent/screens/property_screens/update_property_screen.dart';
import 'package:snaprent/screens/tab_screens/home_screen.dart';
import 'package:snaprent/screens/tab_screens/explore_screen.dart';
import 'package:snaprent/screens/tab_screens/favourite_screen.dart';
import 'package:snaprent/screens/tab_screens/reel_screen.dart';
import 'package:snaprent/screens/token_and_payment/buy_token.dart';
import 'package:snaprent/screens/user_screens/privacy_policy_screen.dart';
import 'package:snaprent/screens/tab_screens/home_widget/my_properties_screen.dart';
import 'package:snaprent/screens/user_screens/profile_screen.dart';
import 'package:snaprent/widgets/app_scaffold.dart';
import 'package:rxdart/rxdart.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final goRouterProvider = Provider<GoRouter>((ref) {
  const initialLocation = '/splash';
  final refresh = GoRouterRefreshStream(
    Rx.merge([
      ref.read(authProvider.notifier).stream,
      ref.read(onboardingProvider.notifier).stream,
      ref.read(locationProvider.notifier).stream,
    ]),
  );

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refresh,
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(
        path: '/login',
        builder: (_, state) {
          final redirectTo = state.uri.queryParameters['redirectTo'];
          return LoginScreen(redirectTo: redirectTo);
        },
      ),
      GoRoute(
        path: '/register',
        builder: (_, state) {
          final redirectTo = state.uri.queryParameters['redirectTo'];
          return RegisterScreen(redirectTo: redirectTo);
        },
      ),
      GoRoute(
        path: '/add_property',
        builder: (_, __) => const AddPropertyScreen(),
      ),
      GoRoute(path: '/buy_token', builder: (_, __) => const BuyTokenScreen()),

      GoRoute(path: '/explore', builder: (_, __) => const ExploreScreen()),
      // GoRoute(
      //   path: '/update_property/:propertyId',
      //   builder: (_, state) {
      //     final propertyId = state.pathParameters['propertyId']!;
      //     return UpdatePropertyScreen(propertyId: propertyId);
      //   },
      // ),
      // GoRoute(
      //   path: '/update_property/media/:propertyId',
      //   builder: (_, state) {
      //     final propertyId = state.pathParameters['propertyId']!;
      //     return UpdatePropertyMediaScreen(propertyId: propertyId);
      //   },
      // ),
      GoRoute(
        path: '/property/:propertyId',
        builder: (_, state) {
          final propertyId = state.pathParameters['propertyId']!;
          return PropertyScreen(propertyId: propertyId);
        },
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/location_gate',
        builder: (_, __) => const LocationGateScreen(),
      ),
      GoRoute(path: '/reels', builder: (_, __) => const PropertyReelsScreen()),
      ShellRoute(
        builder: (context, state, child) => AppScaffold(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
          GoRoute(
            path: '/favourite',
            builder: (_, __) => const FavouriteScreen(),
          ),
          GoRoute(
            path: '/my_properties',
            builder: (_, __) => const MyPropertiesScreen(),
          ),
          GoRoute(
            path: '/privacy_policy',
            builder: (_, __) => const PrivacyPolicyScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const ScreenNotFound(),
    redirect: (context, state) {
      final loc = state.uri.path;
      final authState = ref.read(authProvider);
      final seenOnboarding = ref.read(onboardingProvider);
      final isCountrySelected = ref.read(locationProvider).country != null;

      if (loc == '/splash') {
        if (authState.isLoading) return null;
        if (!seenOnboarding) return '/onboarding';
        if (!isCountrySelected) return '/location_gate';
        return '/home';
      }

      if (authState.isLoading) return null;

      if (!seenOnboarding && loc != '/onboarding') return '/onboarding';

      if (seenOnboarding && !isCountrySelected && loc != '/location_gate')
        return '/location_gate';

      if (seenOnboarding &&
          isCountrySelected &&
          (loc == '/onboarding' || loc == '/location_gate'))
        return '/home';

      final isAuthed = authState.maybeWhen(
        data: (user) => user != null,
        orElse: () => false,
      );
      final hasAuthError = authState.hasError;
      const publicRoutes = {
        '/onboarding',
        '/login',
        '/register',
        '/explore',
        '/location_gate',
        '/home',
        '/privacy_policy',
        '/paypal/success',
        '/favourite',
        '/reels',
      };
      final isPropertyRoute = loc.startsWith('/property/');
      final isPublicRoute = publicRoutes.contains(loc) || isPropertyRoute;

      if (isAuthed && (loc == '/login' || loc == '/register')) return '/home';
      if ((hasAuthError || !isAuthed) && !isPublicRoute) {
        final encoded = Uri.encodeComponent(loc);
        return '/login?redirectTo=$encoded';
      }

      return null;
    },
  );
});
