import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sfds_mobile/core/services/secure_storage_service.dart';

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

String get _baseUrl {
  if (kIsWeb) {
    return 'http://localhost:5000/api/v1';
  }
  // Use host machine's local IP (192.168.105.93) so both real devices 
  // and emulators on the same network can access the backend server.
  return 'http://192.168.105.93:5000/api/v1';
}

/// Global Dio client provider.
final dioClientProvider = Provider<DioClient>((ref) => DioClient._());

/// [DioClient] — single configured Dio instance for the whole app.
///
/// Features:
///  - Attaches `Authorization: Bearer <token>` on every request.
///  - Intercepts 401 → tries to refresh access token automatically.
///  - On refresh failure → clears tokens (forces re-login).
class DioClient {
  DioClient._() {
    _dio = Dio(
      BaseOptions(
        baseUrl:        _baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept':       'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(_dio),
      LogInterceptor(
        requestBody:  true,
        responseBody: true,
        logPrint: (o) => debugPrint('[DIO] $o'),
      ),
    ]);
  }

  late final Dio _dio;

  Dio get dio => _dio;
}

/// Attaches access token to requests and handles automatic token refresh on 401.
class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._dio);

  final Dio _dio;
  bool _isRefreshing = false;

  final _storage = SecureStorageService.instance;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(StorageKeys.accessToken);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Only handle 401 Unauthorized and avoid infinite loop
    if (err.response?.statusCode != 401 || _isRefreshing) {
      return handler.next(err);
    }

    _isRefreshing = true;

    try {
      final refreshToken = await _storage.read(StorageKeys.refreshToken);
      if (refreshToken == null) {
        _clearTokens();
        return handler.next(err);
      }

      // Call refresh endpoint (bypass interceptor with a fresh Dio instance)
      final refreshDio = Dio(BaseOptions(baseUrl: _baseUrl));
      final res = await refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final newAccessToken = res.data['accessToken'] as String;
      await _storage.write(StorageKeys.accessToken, newAccessToken);

      // Retry original request with the new token
      final opts = err.requestOptions;
      opts.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await _dio.fetch(opts);
      return handler.resolve(retryResponse);
    } catch (_) {
      await _clearTokens();
      return handler.next(err);
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> _clearTokens() async {
    await _storage.deleteAll();
  }
}

// ignore: avoid_print
void debugPrint(String msg) => print(msg);
