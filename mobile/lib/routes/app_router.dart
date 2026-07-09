import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sfds_mobile/features/auth/screens/splash_screen.dart';
import 'package:sfds_mobile/features/auth/screens/login_screen.dart';

abstract class AppRoutes {
  static const splash = '/';
  static const login  = '/login';
}

class AppRouter {
  AppRouter._();

  static final router = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
    ],
  );
}
