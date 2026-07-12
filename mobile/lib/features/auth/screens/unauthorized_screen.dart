import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sfds_mobile/core/theme/app_theme.dart';
import 'package:sfds_mobile/features/auth/providers/auth_provider.dart';
import 'package:sfds_mobile/routes/app_router.dart';

/// Shown when a user tries to access a route not allowed for their role.
class UnauthorizedScreen extends ConsumerWidget {
  const UnauthorizedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppTheme.error.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    color: AppTheme.error,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Access Denied',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "You don't have permission to access this page.\nPlease contact your administrator.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                    fontFamily: 'Poppins',
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (user != null) {
                        // Go back to their allowed dashboard
                        try {
                          final route = _dashboardRoute(user.role);
                          context.go(route);
                        } catch (_) {
                          context.go(AppRoutes.login);
                        }
                      } else {
                        context.go(AppRoutes.login);
                      }
                    },
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text(
                      'Go to My Dashboard',
                      style: TextStyle(fontFamily: 'Poppins'),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () async {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) context.go(AppRoutes.login);
                  },
                  child: Text(
                    'Sign out',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _dashboardRoute(String role) {
    switch (role) {
      case 'admin':               return AppRoutes.adminDashboard;
      case 'agricultural_officer': return AppRoutes.officerDashboard;
      case 'cashier':             return AppRoutes.cashierDashboard;
      case 'warehouse_officer':   return AppRoutes.warehouseDashboard;
      case 'farmer':              return AppRoutes.farmerDashboard;
      default: throw ArgumentError('Unknown role');
    }
  }
}
