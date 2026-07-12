import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sfds_mobile/core/constants/user_roles.dart';
import 'package:sfds_mobile/features/auth/providers/auth_provider.dart';
import 'package:sfds_mobile/features/auth/screens/auth_landing_screen.dart';
import 'package:sfds_mobile/features/auth/screens/farmer_login_screen.dart';
import 'package:sfds_mobile/features/auth/screens/login_screen.dart';
import 'package:sfds_mobile/features/auth/screens/splash_screen.dart';
import 'package:sfds_mobile/features/auth/screens/unauthorized_screen.dart';

// ── Route Paths ───────────────────────────────────────────────

abstract class AppRoutes {
  static const splash             = '/';
  static const login              = '/login';
  static const staffLogin         = '/login/staff';
  static const farmerLogin        = '/login/farmer';
  static const unauthorized       = '/unauthorized';

  // Staff dashboards (each role gets its own route)
  static const adminDashboard     = '/admin/dashboard';
  static const officerDashboard   = '/officer/dashboard';
  static const cashierDashboard   = '/cashier/dashboard';
  static const warehouseDashboard = '/warehouse/dashboard';
  static const farmerDashboard    = '/farmer/dashboard';
}

// ── Router Provider ───────────────────────────────────────────

final routerProvider = Provider<GoRouter>((ref) {
  // Build router once
  final router = AppRouter.buildRouter(ref);

  // Dynamically refresh the router when authState changes,
  // without re-instantiating the GoRouter (which resets splash screen state).
  ref.listen(authProvider, (previous, next) {
    print('[ROUTER] Auth state changed: ${previous?.runtimeType} -> ${next.runtimeType}. Refreshing...');
    router.refresh();
  });

  return router;
});

// ── App Router ─────────────────────────────────────────────────

class AppRouter {
  AppRouter._();

  static GoRouter buildRouter(Ref ref) {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      debugLogDiagnostics: true,

      // ── Global Redirect Guard ──────────────────────────────
      redirect: (context, state) {
        final location = state.matchedLocation;
        final authState = ref.read(authProvider);

        print('[ROUTER] Redirect guard run: location=$location, authState=${authState.runtimeType}');

        // Always allow public routes
        final publicRoutes = [
          AppRoutes.splash,
          AppRoutes.login,
          AppRoutes.staffLogin,
          AppRoutes.farmerLogin,
          AppRoutes.unauthorized
        ];
        if (publicRoutes.contains(location)) return null;

        // If not authenticated, push to login
        if (authState is! AuthAuthenticated) {
          print('[ROUTER] Guard triggered: User not authenticated. Redirecting to login.');
          return AppRoutes.login;
        }

        // Role-based access control
        final role = authState.user.role;
        final allowed = _allowedRoutes(role);
        if (!allowed.contains(location)) {
          print('[ROUTER] Guard triggered: Role "$role" not authorized for "$location".');
          return AppRoutes.unauthorized;
        }

        return null; // allow navigation
      },

      routes: [
        // ── Auth ───────────────────────────────────────────
        GoRoute(
          path: AppRoutes.splash,
          name: 'splash',
          builder: (_, __) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          name: 'login',
          builder: (_, __) => const AuthLandingScreen(),
        ),
        GoRoute(
          path: AppRoutes.staffLogin,
          name: 'staff-login',
          builder: (_, __) => const StaffLoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.farmerLogin,
          name: 'farmer-login',
          builder: (_, __) => const FarmerLoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.unauthorized,
          name: 'unauthorized',
          builder: (_, __) => const UnauthorizedScreen(),
        ),

        // ── Admin ──────────────────────────────────────────
        GoRoute(
          path: AppRoutes.adminDashboard,
          name: 'admin-dashboard',
          builder: (_, __) => const _RoleDashboard(
            role: UserRole.admin,
            color: Color(0xFF1F6FEB),
            icon: Icons.admin_panel_settings_rounded,
          ),
        ),

        // ── Agriculture Officer ────────────────────────────
        GoRoute(
          path: AppRoutes.officerDashboard,
          name: 'officer-dashboard',
          builder: (_, __) => const _RoleDashboard(
            role: UserRole.agriculturalOfficer,
            color: Color(0xFF2E7D32),
            icon: Icons.agriculture_rounded,
          ),
        ),

        // ── Cashier ────────────────────────────────────────
        GoRoute(
          path: AppRoutes.cashierDashboard,
          name: 'cashier-dashboard',
          builder: (_, __) => const _RoleDashboard(
            role: UserRole.cashier,
            color: Color(0xFFF9A825),
            icon: Icons.point_of_sale_rounded,
          ),
        ),

        // ── Warehouse Officer ──────────────────────────────
        GoRoute(
          path: AppRoutes.warehouseDashboard,
          name: 'warehouse-dashboard',
          builder: (_, __) => const _RoleDashboard(
            role: UserRole.warehouseOfficer,
            color: Color(0xFF7B1FA2),
            icon: Icons.warehouse_rounded,
          ),
        ),

        // ── Farmer ────────────────────────────────────────
        GoRoute(
          path: AppRoutes.farmerDashboard,
          name: 'farmer-dashboard',
          builder: (_, __) => const _RoleDashboard(
            role: UserRole.farmer,
            color: Color(0xFF00897B),
            icon: Icons.grass_rounded,
          ),
        ),
      ],
    );
  }

  /// Routes each role is allowed to access.
  static Set<String> _allowedRoutes(String role) {
    switch (role) {
      case UserRole.admin:
        return {
          AppRoutes.adminDashboard,
          AppRoutes.officerDashboard,
          AppRoutes.cashierDashboard,
          AppRoutes.warehouseDashboard,
        };
      case UserRole.agriculturalOfficer:
        return {AppRoutes.officerDashboard};
      case UserRole.cashier:
        return {AppRoutes.cashierDashboard};
      case UserRole.warehouseOfficer:
        return {AppRoutes.warehouseDashboard};
      case UserRole.farmer:
        return {AppRoutes.farmerDashboard};
      default:
        return {};
    }
  }
}

// ── Role Dashboard Placeholder ─────────────────────────────────

class _RoleDashboard extends ConsumerWidget {
  const _RoleDashboard({
    required this.role,
    required this.color,
    required this.icon,
  });

  final String role;
  final Color  color;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        elevation: 0,
        title: Text(
          UserRole.label(role),
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: Colors.white,
            fontSize: 16,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white70),
            tooltip: 'Logout',
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withOpacity(0.5), width: 2),
                ),
                child: Icon(icon, color: color, size: 48),
              ),
              const SizedBox(height: 24),

              Text(
                'Welcome, ${user?.name ?? 'User'}!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withOpacity(0.4)),
                ),
                child: Text(
                  UserRole.label(role),
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                'Subsystem Access Verified\nDashboard modules loaded successfully.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white54,
                  fontFamily: 'Poppins',
                  height: 1.7,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
