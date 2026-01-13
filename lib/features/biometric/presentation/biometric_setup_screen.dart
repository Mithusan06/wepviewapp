import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/services/biometric_service.dart';
import '../../../presentation/theme/brand_theme.dart';
import '../../../presentation/navigation/app_router.dart';

/// Biometric Setup Screen - Allow user to enable biometric authentication
class BiometricSetupScreen extends ConsumerStatefulWidget {
  const BiometricSetupScreen({super.key});

  @override
  ConsumerState<BiometricSetupScreen> createState() => _BiometricSetupScreenState();
}

class _BiometricSetupScreenState extends ConsumerState<BiometricSetupScreen> {
  bool _isLoading = false;
  List<BiometricType> _availableBiometrics = [];

  @override
  void initState() {
    super.initState();
    _loadBiometrics();
  }

  Future<void> _loadBiometrics() async {
    final biometricService = getIt<BiometricService>();
    final biometrics = await biometricService.getAvailableBiometrics();
    setState(() {
      _availableBiometrics = biometrics;
    });
  }

  String _getBiometricIcon() {
    if (_availableBiometrics.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'Fingerprint';
    }
    return 'Biometric';
  }

  IconData _getBiometricIconData() {
    if (_availableBiometrics.contains(BiometricType.face)) {
      return Icons.face;
    } else if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return Icons.fingerprint;
    }
    return Icons.security;
  }

  Future<void> _enableBiometric() async {
    setState(() => _isLoading = true);

    try {
      final biometricService = getIt<BiometricService>();
      final authenticated = await biometricService.authenticate(
        localizedReason: 'Enable biometric login for quick access',
      );

      if (authenticated) {
        await biometricService.enableBiometric();
        if (mounted) {
          _navigateToDashboard();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Biometric authentication failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _skipBiometric() {
    _navigateToDashboard();
  }

  void _navigateToDashboard() {
    context.go(AppRouter.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrandTheme.keyLight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Biometric Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: BrandTheme.brandBg.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getBiometricIconData(),
                  size: 60,
                  color: BrandTheme.brandBg,
                ),
              ),

              const SizedBox(height: 32),

              // Title
              Text(
                'Enable ${_getBiometricIcon()}',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: BrandTheme.keyDark,
                  fontFamily: BrandTheme.brandFont,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Description
              Text(
                'Use ${_getBiometricIcon()} for faster and more secure access to your dashboard.',
                style: TextStyle(
                  fontSize: 16,
                  color: BrandTheme.shadowGrey,
                  fontFamily: BrandTheme.brandFont,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(),

              // Enable Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _enableBiometric,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BrandTheme.brandBg,
                    foregroundColor: BrandTheme.keyLight,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              BrandTheme.keyLight,
                            ),
                          ),
                        )
                      : Text(
                          'Enable ${_getBiometricIcon()}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: BrandTheme.brandFont,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 16),

              // Skip Button
              TextButton(
                onPressed: _isLoading ? null : _skipBiometric,
                child: Text(
                  'Skip for now',
                  style: TextStyle(
                    fontSize: 16,
                    color: BrandTheme.shadowGrey,
                    fontFamily: BrandTheme.brandFont,
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
