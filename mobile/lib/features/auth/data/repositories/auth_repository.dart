import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sfds_mobile/core/network/dio_client.dart';
import 'package:sfds_mobile/core/services/secure_storage_service.dart';
import 'package:sfds_mobile/features/auth/data/models/user_model.dart';

/// Result object for login.
class LoginResult {
  final UserModel user;
  const LoginResult({required this.user});
}

/// Auth repository provider — depends on [DioClient].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioClientProvider).dio;
  return AuthRepository(dio: dio);
});

/// [AuthRepository] — handles all API calls for authentication.
///
/// Responsibilities:
///  - Call REST endpoints (login, logout, refresh, me)
///  - Persist / clear tokens in [SecureStorageService]
///  - Return parsed models to providers
class AuthRepository {
  AuthRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;
  final _storage = SecureStorageService.instance;

  // ── Login ────────────────────────────────────────────────────

  Future<LoginResult> login({
    required String username,
    required String password,
  }) async {
    try {
      final res = await _dio.post('/auth/login', data: {
        'username': username,
        'password': password,
      });

      final body = res.data as Map<String, dynamic>;
      final user = UserModel.fromJson(body['user'] as Map<String, dynamic>);

      // Persist tokens securely
      await Future.wait([
        _storage.write(StorageKeys.accessToken,  body['accessToken']  as String),
        _storage.write(StorageKeys.refreshToken, body['refreshToken'] as String),
        _storage.write(StorageKeys.user,         user.toJsonString()),
      ]);

      return LoginResult(user: user);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // ── Logout ───────────────────────────────────────────────────

  Future<void> logout() async {
    try {
      final refreshToken = await _storage.read(StorageKeys.refreshToken);
      if (refreshToken != null) {
        await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
      }
    } catch (_) {
      // Best-effort — always clear local tokens
    } finally {
      await _storage.deleteAll();
    }
  }

  // ── Current User ─────────────────────────────────────────────

  /// Fetch fresh user data from API (requires valid access token).
  Future<UserModel> getMe() async {
    try {
      final res  = await _dio.get('/auth/me');
      final user = UserModel.fromJson(
        res.data['user'] as Map<String, dynamic>,
      );
      // Refresh cached user
      await _storage.write(StorageKeys.user, user.toJsonString());
      return user;
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // ── Token Utils ──────────────────────────────────────────────

  /// Returns true if a local access token exists (doesn't verify with server).
  Future<bool> hasToken() => _storage.containsKey(StorageKeys.accessToken);

  /// Returns the cached user from secure storage (no network call).
  Future<UserModel?> getCachedUser() async {
    final json = await _storage.read(StorageKeys.user);
    if (json == null) return null;
    return UserModel.fromJsonString(json);
  }

  // ── Error Mapping ─────────────────────────────────────────────

  Exception _mapError(DioException e) {
    final data    = e.response?.data;
    final message = (data is Map) ? (data['message'] as String?) : null;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return Exception('Connection timed out. Check your network.');
      case DioExceptionType.connectionError:
        return Exception('Cannot reach the server. Check your connection.');
      default:
        return Exception(message ?? 'An unexpected error occurred.');
    }
  }
}
