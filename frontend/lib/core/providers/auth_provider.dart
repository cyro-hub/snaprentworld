import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:snaprent/core/models/auth/auth_state.dart';
import 'package:snaprent/core/models/auth/user.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';
import 'package:snaprent/core/routes_config/go_router.dart';
import 'package:snaprent/core/services/api_service.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  throw UnimplementedError();
});

final refreshTokenFnProvider =
    Provider<Future<Map<String, dynamic>> Function(String refreshToken)>(
      (ref) => throw UnimplementedError(),
    );

final authProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<AuthState?>>((ref) {
      final secureStorage = ref.watch(secureStorageProvider);
      final refreshTokenFn = ref.watch(refreshTokenFnProvider);
      return AuthNotifier(ref, secureStorage, refreshTokenFn);
    });

class AuthNotifier extends StateNotifier<AsyncValue<AuthState?>> {
  final Ref ref;
  final FlutterSecureStorage _secureStorage;
  final Future<Map<String, dynamic>> Function(String refreshToken)
  _refreshTokenFn;
  static const _authKey = 'authState';

  AuthNotifier(this.ref, this._secureStorage, this._refreshTokenFn)
    : super(const AsyncValue.data(null));

  Future<void> loadFromStorage() async {
    try {
      final authJson = await _secureStorage.read(key: _authKey);
      if (authJson != null) {
        final authState = AuthState.fromJson(jsonDecode(authJson));
        state = AsyncValue.data(authState);
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (e, stack) {
      state = AsyncValue.error('Failed to load auth state', stack);
      await _secureStorage.delete(key: _authKey);
    }
  }

  Future<void> login(
    String email,
    String password, {
    String? redirectTo,
  }) async {
    state = const AsyncValue.loading();
    try {
      final api = ref.read(apiServiceProvider);
      final data = await api.post('auth', {
        'email': email,
        'password': password,
      });

      final tokens = data['data']?['tokens'];
      final userJson = data['data']?['user'];

      final expiresIn = tokens['expiresIn']?.toString() ?? '15m';
      final expiresAt = parseExpiry(expiresIn);

      final userModel = User.fromJson(userJson);
      final authState = AuthState(
        availableToken: tokens['availableToken'],
        accessToken: tokens['accessToken'],
        refreshToken: tokens['refreshToken'],
        expiresAt: expiresAt,
        userId: userJson["_id"],
        user: userModel,
      );

      state = AsyncValue.data(authState);
      await _secureStorage.write(
        key: _authKey,
        value: jsonEncode(authState.toJson()),
      );
      redirect(redirectTo);
    } on Exception catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> register(
    String fullName,
    String email,
    String password, {
    String? redirectTo,
  }) async {
    // state = const AsyncValue.loading();
    try {
      final api = ref.read(apiServiceProvider);
      final data = await api.post('auth/register', {
        'email': email,
        'password': password,
        'fullName': fullName,
      });

      final tokens = data['data']?['tokens'];
      final userJson = data['data']?['user'];
      if (tokens == null || userJson == null) {
        throw Exception("Invalid register response from server");
      }

      final expiresIn = tokens['expiresIn']?.toString() ?? '15m';
      final expiresAt = parseExpiry(expiresIn);

      final userModel = User.fromJson(userJson);
      final authState = AuthState(
        availableToken: tokens['availableToken'],
        accessToken: tokens['accessToken'],
        refreshToken: tokens['refreshToken'],
        expiresAt: expiresAt,
        userId: userJson["_id"],
        user: userModel,
      );

      state = AsyncValue.data(authState);
      await _secureStorage.write(
        key: _authKey,
        value: jsonEncode(authState.toJson()),
      );

      ref
          .read(snackbarNotifierProvider.notifier)
          .show("Welcome to snaprent", type: SnackbarType.success);
      redirect(redirectTo);
    } on Exception catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> handleGoogleSignIn({String? redirectTo}) async {
    try {
      final GoogleSignIn signIn = GoogleSignIn.instance;
      await signIn.initialize(
        serverClientId: dotenv.env['GOOGLE_CLIENT_ID'] ?? "",
      );

      final GoogleSignInAccount? googleUser = await signIn.authenticate();
      if (googleUser == null) {
        return;
      }

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      if (idToken == null) {
        throw Exception("Google ID token not available");
      }

      final api = ref.read(apiServiceProvider);
      final data = await api.post('auth/google', {
        'email': googleUser.email,
        'idToken': idToken,
      });

      final tokens = data['data']?['tokens'];
      final userJson = data['data']?['user'];
      if (tokens == null || userJson == null) {
        throw Exception("Invalid login response");
      }

      final expiresIn = tokens['expiresIn']?.toString() ?? '1h';
      final expiresAt = parseExpiry(expiresIn);
      final userModel = User.fromJson(userJson);
      final authState = AuthState(
        availableToken: tokens['availableToken'],
        accessToken: tokens['accessToken'],
        refreshToken: tokens['refreshToken'],
        expiresAt: expiresAt,
        userId: userJson["_id"],
        user: userModel,
      );
      state = AsyncValue.data(authState);
      await _secureStorage.write(
        key: _authKey,
        value: jsonEncode(authState.toJson()),
      );
      redirect(redirectTo);
    } on Exception catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<bool> refreshAndSaveTokens() async {
    final authState = state.valueOrNull;
    if (authState == null) return false;

    try {
      final newTokens = await _refreshTokenFn(authState.refreshToken);
      final newAuthState = authState.copyWith(
        accessToken: newTokens['accessToken'] as String,
        refreshToken: newTokens['refreshToken'] as String,
        expiresAt: DateTime.now().add(const Duration(minutes: 10)),
      );
      state = AsyncValue.data(newAuthState);
      await _secureStorage.write(
        key: _authKey,
        value: jsonEncode(newAuthState.toJson()),
      );
      return true;
    } on Exception catch (_) {
      await logout();
      return false;
    }
  }

  Future<void> logout() async {
    state = const AsyncValue.data(null);
    await _secureStorage.delete(key: _authKey);
  }

  Future<void> updateUser(Map<String, dynamic> userData) async {
    final authState = state.valueOrNull;
    if (authState == null) return;

    try {
      final updatedUser = User.fromJson(userData);
      final updatedAuthState = authState.copyWith(user: updatedUser);
      state = AsyncValue.data(updatedAuthState);
      await _secureStorage.write(
        key: _authKey,
        value: jsonEncode(updatedAuthState.toJson()),
      );
    } catch (e, stack) {
      debugPrintStack(stackTrace: stack);
    }
  }

  DateTime parseExpiry(String expiresIn) {
    if (expiresIn.endsWith('m')) {
      final minutes = int.tryParse(expiresIn.replaceAll('m', '')) ?? 15;
      return DateTime.now().add(Duration(minutes: minutes));
    } else if (expiresIn.endsWith('h')) {
      final hours = int.tryParse(expiresIn.replaceAll('h', '')) ?? 1;
      return DateTime.now().add(Duration(hours: hours));
    }
    return DateTime.now().add(const Duration(minutes: 15));
  }

  void redirect(String? path) {
    final router = ref.read(goRouterProvider);
    if (path != null && path.isNotEmpty) {
      router.go(path);
    } else {
      router.go('/home');
    }
  }
}
