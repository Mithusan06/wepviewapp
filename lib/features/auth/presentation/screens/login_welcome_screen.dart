import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/service_locator.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/biometric_service.dart';
import '../../../../presentation/theme/brand_theme.dart';
import '../../../../presentation/navigation/app_router.dart';
import 'dart:io' show Platform;

/// Login Welcome Screen - Based on reference LoginWelcomePageView
class LoginWelcomeScreen extends ConsumerStatefulWidget {
  const LoginWelcomeScreen({super.key});

  @override
  ConsumerState<LoginWelcomeScreen> createState() => _LoginWelcomeScreenState();
}

class _LoginWelcomeScreenState extends ConsumerState<LoginWelcomeScreen> {
  bool _isLoading = false;

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);

    try {
      final authService = getIt<AuthService>();
      final account = await authService.signInWithGoogle();

      if (account != null && mounted) {
        _navigateToBiometricSetup();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleAppleSignIn() async {
    setState(() => _isLoading = true);

    try {
      final authService = getIt<AuthService>();
      final credential = await authService.signInWithApple();

      if (credential != null && mounted) {
        _navigateToBiometricSetup();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleFacebookSignIn() async {
    setState(() => _isLoading = true);

    try {
      final authService = getIt<AuthService>();
      final result = await authService.signInWithFacebook();

      if (result != null && mounted) {
        _navigateToBiometricSetup();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _navigateToBiometricSetup() async {
    final biometricService = getIt<BiometricService>();
    final isAvailable = await biometricService.isBiometricAvailable();

    if (mounted) {
      if (isAvailable) {
        context.go(AppRouter.biometricSetup);
      } else {
        context.go(AppRouter.dashboard);
      }
    }
  }

  void _navigateToEmailLogin() {
    context.push(AppRouter.emailLogin);
  }

  void _skipLogin() {
    // Navigate directly to dashboard without authentication
    context.go(AppRouter.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: BrandTheme.keyDark,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top Section with Image
            Column(
              children: [
                // Top Image
                Container(
                  height: size.height / 3.5,
                  decoration: BoxDecoration(
                    color: BrandTheme.brandBg.withValues(alpha: 0.2),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.image,
                      size: 80,
                      color: BrandTheme.keyLight,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Middle Logo/Image
                Container(
                  height: size.height / 6,
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Center(
                    child: Text(
                      'Welcome Back',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: BrandTheme.keyLight,
                        fontFamily: BrandTheme.brandFont,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Login Buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(60.0, 8.0, 60.0, 8.0),
                  child: Column(
                    children: [
                      // Apple Sign In (iOS only)
                      if (Platform.isIOS) ...[
                        _buildSocialButton(
                          onTap: _handleAppleSignIn,
                          icon: Icons.apple,
                          label: 'Continue with Apple',
                          backgroundColor: BrandTheme.keyLight,
                          textColor: BrandTheme.keyDark,
                        ),
                        const SizedBox(height: 8),
                      ],

                      // Google Sign In
                      _buildSocialButton(
                        onTap: _handleGoogleSignIn,
                        icon: Icons.g_mobiledata,
                        label: 'Continue with Google',
                        backgroundColor: BrandTheme.keyLight,
                        textColor: BrandTheme.keyDark,
                      ),

                      const SizedBox(height: 8),

                      // Facebook Sign In
                      _buildSocialButton(
                        onTap: _handleFacebookSignIn,
                        icon: Icons.facebook,
                        label: 'Continue with Facebook',
                        backgroundColor: const Color(0xFFF2F2F2),
                        textColor: BrandTheme.facebook,
                      ),

                      const SizedBox(height: 16),

                      // Divider
                      _buildDivider(),

                      const SizedBox(height: 8),

                      // Email Login
                      _buildEmailButton(),

                      const SizedBox(height: 24),

                      // Skip Button - NEW
                      _buildSkipButton(),
                    ],
                  ),
                ),
              ],
            ),

            // Bottom Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  if (_isLoading)
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          BrandTheme.brandBg,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 24),

                  const SizedBox(height: 8),

                  // Terms and Privacy
                  _buildTermsText(),

                  const SizedBox(height: 16),

                  // Footer
                  Text(
                    '© ${DateTime.now().year} WebView Dashboard',
                    style: TextStyle(
                      color: BrandTheme.shadowGrey,
                      fontSize: 12,
                      fontFamily: BrandTheme.brandFont,
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required VoidCallback onTap,
    required IconData icon,
    required String label,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return InkWell(
      onTap: _isLoading ? null : onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.0),
          color: backgroundColor,
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: textColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  fontFamily: BrandTheme.brandFont,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailButton() {
    return InkWell(
      onTap: _isLoading ? null : _navigateToEmailLogin,
      child: SizedBox(
        height: 30,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.mail_outline,
                size: 15,
                color: BrandTheme.shadowGrey,
              ),
              const SizedBox(width: 6),
              Text(
                'Continue with Email',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: BrandTheme.shadowGrey,
                  fontFamily: BrandTheme.brandFont,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkipButton() {
    return InkWell(
      onTap: _isLoading ? null : _skipLogin,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25.0),
          border: Border.all(
            color: BrandTheme.brandBg,
            width: 2,
          ),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.arrow_forward,
                size: 20,
                color: BrandTheme.brandBg,
              ),
              const SizedBox(width: 8),
              Text(
                'Skip & Continue to Dashboard',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: BrandTheme.brandBg,
                  fontFamily: BrandTheme.brandFont,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Divider(color: BrandTheme.shadwoAsh),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'or',
            style: TextStyle(
              color: BrandTheme.shadwoAsh,
              fontSize: 14,
              fontFamily: BrandTheme.brandFont,
            ),
          ),
        ),
        Expanded(
          child: Divider(color: BrandTheme.shadwoAsh),
        ),
      ],
    );
  }

  Widget _buildTermsText() {
    return Container(
      alignment: Alignment.center,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: Text.rich(
        TextSpan(
          style: TextStyle(
            color: BrandTheme.shadowGrey,
            fontSize: 12,
            fontFamily: BrandTheme.brandFont,
          ),
          children: const [
            TextSpan(text: 'By continuing, you agree to our '),
            TextSpan(
              text: 'Terms of Service',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: ' and '),
            TextSpan(
              text: 'Privacy Policy',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
