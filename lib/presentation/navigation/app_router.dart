import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_welcome_screen.dart';
import '../../features/auth/presentation/screens/email_login_screen.dart';
import '../../features/biometric/presentation/biometric_setup_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';

/// App navigation routes
class AppRouter {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String loginWelcome = '/login';
  static const String emailLogin = '/login/email';
  static const String biometricSetup = '/biometric-setup';
  static const String dashboard = '/dashboard';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(
        path: splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: loginWelcome,
        name: 'loginWelcome',
        builder: (context, state) => const LoginWelcomeScreen(),
      ),
      GoRoute(
        path: emailLogin,
        name: 'emailLogin',
        builder: (context, state) => const EmailLoginScreen(),
      ),
      GoRoute(
        path: biometricSetup,
        name: 'biometricSetup',
        builder: (context, state) => const BiometricSetupScreen(),
      ),
      GoRoute(
        path: dashboard,
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
    ],
  );
}
