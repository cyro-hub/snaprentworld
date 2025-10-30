import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:snaprent/core/providers/auth_provider.dart';
import 'package:snaprent/core/routes_config/go_router.dart';
import 'package:snaprent/core/services/api_service.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiService.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  bool isRefreshing = false;
  Completer<void>? refreshCompleter;

  dio.interceptors.add(
    RetryInterceptor(
      dio: dio,
      retries: 3,
      retryDelays: const [
        Duration(seconds: 1),
        Duration(seconds: 2),
        Duration(seconds: 3),
      ],
      retryEvaluator: (error, attempt) {
        return error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.badResponse &&
                (error.response?.statusCode ?? 0) >= 500;
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final authState = ref.read(authProvider).valueOrNull;
        if (authState != null) {
          options.headers[HttpHeaders.authorizationHeader] =
              'Bearer ${authState.accessToken}';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        final status = e.response?.statusCode;
        final authNotifier = ref.read(authProvider.notifier);
        final router = ref.read(goRouterProvider);

        if (status == 401) {
          if (isRefreshing) {
            try {
              await refreshCompleter?.future;
              final newAuth = ref.read(authProvider).valueOrNull;
              if (newAuth != null) {
                e.requestOptions.headers[HttpHeaders.authorizationHeader] =
                    'Bearer ${newAuth.accessToken}';
                return handler.resolve(await dio.fetch(e.requestOptions));
              }
            } catch (_) {
              return handler.next(e);
            }
          }

          isRefreshing = true;
          refreshCompleter = Completer();

          try {
            final didRefresh = await authNotifier.refreshAndSaveTokens();
            if (didRefresh) {
              final newAuth = ref.read(authProvider).valueOrNull;
              if (newAuth != null) {
                e.requestOptions.headers[HttpHeaders.authorizationHeader] =
                    'Bearer ${newAuth.accessToken}';
                refreshCompleter?.complete();
                return handler.resolve(await dio.fetch(e.requestOptions));
              }
            }

            await authNotifier.logout();
            router.push('/login');

            refreshCompleter?.completeError(
              DioException(
                requestOptions: e.requestOptions,
                error: "Token refresh failed",
              ),
            );
            return handler.next(e);
          } catch (err) {
            refreshCompleter?.completeError(err);
            return handler.next(err is DioException ? err : e);
          } finally {
            isRefreshing = false;
          }
        }

        return handler.next(e);
      },
    ),
  );

  return dio;
});
