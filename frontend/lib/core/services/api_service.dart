import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:snaprent/core/providers/dio_provider.dart';
import 'package:snaprent/core/providers/snackbar_provider.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(ref);
});

class ApiService {
  static final String baseUrl = dotenv.env['BASE_URL'] ?? "";
  static final wranglerUrl = dotenv.env['WRANGLER_URL'] ?? "";

  final Ref _ref;

  ApiService(this._ref);

  Future<dynamic> get(
    String endpoint, [
    Map<String, dynamic>? queryParams,
  ]) async {
    await _checkConnectivity();
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.get(
        '$baseUrl/$endpoint',
        queryParameters: queryParams,
      );

      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic>? body) async {
    await _checkConnectivity();
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.post('$baseUrl/$endpoint', data: body);

      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  Future<dynamic> uploadPropertyFiles(
    String propertyId, {
    required dynamic files,
  }) async {
    final dio = _ref.read(dioProvider);

    try {
      final formData = FormData();

      for (final file in files) {
        final filePath = file is File ? file.path : file.toString();
        formData.files.add(
          MapEntry(
            'files',
            await MultipartFile.fromFile(
              filePath,
              filename: filePath.split('/').last,
            ),
          ),
        );
      }

      final response = await dio.post(
        '$wranglerUrl?propertyId=$propertyId',
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      return response;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    await _checkConnectivity();
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.put('$baseUrl/$endpoint', data: body);
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  Future<dynamic> delete(String endpoint) async {
    await _checkConnectivity();
    final dio = _ref.read(dioProvider);
    try {
      final response = await dio.delete('$baseUrl/$endpoint');
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  static Future<Map<String, dynamic>> refreshTokenFn(
    String refreshToken,
  ) async {
    final dio = Dio(BaseOptions(baseUrl: baseUrl));
    try {
      final response = await dio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to refresh token: ${response.data['message']}');
      }
      return Map<String, dynamic>.from(response.data['data']['tokens']);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Refresh token expired or invalid');
      }
      rethrow;
    }
  }

  void _handleDioError(DioException e) {
    String errorMessage = 'Request failed.';
    if (e.response != null && e.response!.data != null) {
      final dynamic data = e.response!.data;
      if (data is Map && data.containsKey('message')) {
        errorMessage = data['message'];
      } else {
        errorMessage = 'An unexpected error occurred.';
      }
    } else {
      errorMessage = e.message ?? 'An unexpected error occurred.';
    }
    _ref
        .read(snackbarNotifierProvider.notifier)
        .show(errorMessage, type: SnackbarType.error);
    throw Exception(errorMessage);
  }

  Future<void> _checkConnectivity() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    if (!connectivityResult.contains(ConnectivityResult.mobile) &&
        !connectivityResult.contains(ConnectivityResult.wifi) &&
        !connectivityResult.contains(ConnectivityResult.ethernet)) {
      throw Exception('No internet connectivity');
    }
  }
}
