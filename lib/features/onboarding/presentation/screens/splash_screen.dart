import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/service_locator.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../presentation/theme/brand_theme.dart';
import '../../../../presentation/navigation/app_router.dart';

/// Splash screen - Initial loading screen
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Wait for 2 seconds to show splash
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final storageService = getIt<StorageService>();
    final authService = getIt<AuthService>();

    // Check if user is logged in
    final isLoggedIn = await authService.isLoggedIn();

    if (isLoggedIn) {
      // Go directly to dashboard
      if (mounted) context.go(AppRouter.dashboard);
      return;
    }

    // Check if onboarding is completed
    final isOnboardingCompleted = storageService.isOnboardingCompleted();

    if (isOnboardingCompleted) {
      // Go to login
      if (mounted) context.go(AppRouter.loginWelcome);
    } else {
      // Go to onboarding
      if (mounted) context.go(AppRouter.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrandTheme.keyLight,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo placeholder - Replace with actual logo image
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: BrandTheme.brandBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.dashboard,
                size: 60,
                color: BrandTheme.keyLight,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'WebView Dashboard',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: BrandTheme.keyDark,
                fontFamily: BrandTheme.brandFont,
              ),
            ),
            const SizedBox(height: 40),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(BrandTheme.brandBg),
            ),
          ],
        ),
      ),
    );
  }
}
