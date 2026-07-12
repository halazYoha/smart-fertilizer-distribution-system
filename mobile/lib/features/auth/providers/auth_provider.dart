import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sfds_mobile/features/auth/data/models/user_model.dart';
import 'package:sfds_mobile/features/auth/data/repositories/auth_repository.dart';

// ── Auth State ────────────────────────────────────────────────

/// Represents the possible states of the auth flow.
sealed class AuthState {
  const AuthState();
}

class AuthInitial    extends AuthState { const AuthInitial(); }
class AuthLoading    extends AuthState { const AuthLoading(); }
class AuthAuthenticated extends AuthState {
  final UserModel user;
  const AuthAuthenticated(this.user);
}
class AuthUnauthenticated extends AuthState { const AuthUnauthenticated(); }
class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

// ── Auth Notifier ─────────────────────────────────────────────

/// [AuthNotifier] drives the entire auth state machine.
///
/// All screens should watch [authProvider] to react to auth changes.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repo) : super(const AuthInitial());

  final AuthRepository _repo;

  /// Called on Splash Screen to determine if user is already logged in.
  Future<void> checkAuthStatus() async {
    state = const AuthLoading();
    try {
      print('[AUTH] Checking token status...');
      final hasToken = await _repo.hasToken();
      print('[AUTH] Token exists locally: $hasToken');
      if (!hasToken) {
        state = const AuthUnauthenticated();
        return;
      }

      // Try to get fresh user — this will also validate the token
      print('[AUTH] Fetching current user details...');
      final user = await _repo.getMe();
      print('[AUTH] Fetch successful: ${user.username}');
      state = AuthAuthenticated(user);
    } catch (e, stack) {
      print('[AUTH] Error during checkAuthStatus: $e');
      print(stack);
      
      // Safety: Treat as unauthenticated to let user reach the login screen
      try {
        await _repo.logout();
      } catch (err) {
        print('[AUTH] Best-effort logout failed: $err');
      }
      state = const AuthUnauthenticated();
    }
  }

  /// Login with username + password.
  Future<void> login({
    required String username,
    required String password,
  }) async {
    state = const AuthLoading();
    try {
      final result = await _repo.login(username: username, password: password);
      state = AuthAuthenticated(result.user);
    } catch (e) {
      state = AuthError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  /// Logout current session.
  Future<void> logout() async {
    state = const AuthLoading();
    await _repo.logout();
    state = const AuthUnauthenticated();
  }

  /// Clear error state (e.g. when user starts typing again).
  void clearError() {
    if (state is AuthError) state = const AuthUnauthenticated();
  }

  /// Return the current user if authenticated.
  UserModel? get currentUser =>
      state is AuthAuthenticated ? (state as AuthAuthenticated).user : null;
}

// ── Providers ─────────────────────────────────────────────────

/// Primary auth state provider — watch this app-wide.
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return AuthNotifier(repo);
});

/// Convenience provider to get the current user (null if unauthenticated).
final currentUserProvider = Provider<UserModel?>((ref) {
  final state = ref.watch(authProvider);
  return state is AuthAuthenticated ? state.user : null;
});

/// True while auth is being determined (loading state).
final authLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authProvider) is AuthLoading;
});
