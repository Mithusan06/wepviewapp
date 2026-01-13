import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../presentation/theme/brand_theme.dart';
import '../../nfc/presentation/nfc_scan_screen.dart';

/// Dashboard Route Model
class DashboardRoute {
  final String path;
  final String label;
  final IconData icon;

  const DashboardRoute({
    required this.path,
    required this.label,
    required this.icon,
  });
}

/// Dashboard Screen with WebView and Bottom Navigation
/// Base URL: https://nextjs-project-beta-three.vercel.app/
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  late final WebViewController _webViewController;
  bool _isLoading = true;
  bool _canGoBack = false;
  int _currentIndex = 0;
  bool _hasError = false;
  String _errorMessage = '';
  DateTime? _lastActivityTime;
  Timer? _loadingTimeout;

  // Dashboard base URL
  static const String baseUrl = 'https://nextjs-project-beta-three.vercel.app';

  // Timeout duration (30 seconds)
  static const Duration timeoutDuration = Duration(seconds: 30);

  // Dashboard routes
  final List<DashboardRoute> _routes = const [
    DashboardRoute(path: '/', label: 'Home', icon: Icons.home),
    DashboardRoute(path: '/booking', label: 'Booking', icon: Icons.calendar_today),
    DashboardRoute(path: '/payment', label: 'Payment', icon: Icons.payment),
    DashboardRoute(path: '/payment-history', label: 'History', icon: Icons.history),
    DashboardRoute(path: 'nfc', label: 'NFC', icon: Icons.nfc), // NFC special route
  ];

  @override
  void initState() {
    super.initState();
    _lastActivityTime = DateTime.now();
    _initializeWebView();
  }

  @override
  void dispose() {
    _loadingTimeout?.cancel();
    super.dispose();
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            _startLoadingTimeout();
            setState(() {
              _isLoading = true;
              _hasError = false;
              _errorMessage = '';
            });
          },
          onPageFinished: (url) {
            _cancelLoadingTimeout();
            _lastActivityTime = DateTime.now();
            setState(() {
              _isLoading = false;
              _hasError = false;
            });
            _updateNavigationState();
          },
          onWebResourceError: (error) {
            _cancelLoadingTimeout();
            setState(() {
              _isLoading = false;
              _hasError = true;
              _errorMessage = error.description;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse('$baseUrl/'));
  }

  void _startLoadingTimeout() {
    _cancelLoadingTimeout();
    _loadingTimeout = Timer(timeoutDuration, () {
      if (_isLoading && mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = 'Loading timeout. Please check your connection and try again.';
        });
        _showTimeoutSnackBar();
      }
    });
  }

  void _cancelLoadingTimeout() {
    _loadingTimeout?.cancel();
    _loadingTimeout = null;
  }

  void _showTimeoutSnackBar() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: BrandTheme.keyLight),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Loading is taking longer than usual. Tap retry to reload.'),
            ),
          ],
        ),
        backgroundColor: Colors.orange,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Retry',
          textColor: BrandTheme.keyLight,
          onPressed: _retryCurrentPage,
        ),
      ),
    );
  }

  Future<void> _updateNavigationState() async {
    final canGoBack = await _webViewController.canGoBack();
    setState(() {
      _canGoBack = canGoBack;
    });
  }

  void _navigateToRoute(int index) {
    setState(() {
      _currentIndex = index;
      _hasError = false;
    });

    // Check if it's NFC route - just update state, don't navigate
    if (_routes[index].path == 'nfc') {
      return;
    }

    // Check for inactivity for WebView routes
    if (_lastActivityTime != null) {
      final inactiveDuration = DateTime.now().difference(_lastActivityTime!);
      if (inactiveDuration.inMinutes > 5) {
        _showInactivityWarning(index);
        return;
      }
    }

    // Load WebView route
    final route = _routes[index];
    _webViewController.loadRequest(Uri.parse('$baseUrl${route.path}'));
    _lastActivityTime = DateTime.now();
  }

  void _showInactivityWarning(int targetIndex) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.info_outline, color: BrandTheme.keyLight),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Loading may take longer due to inactivity...'),
            ),
          ],
        ),
        backgroundColor: BrandTheme.brandBg,
        duration: const Duration(seconds: 2),
      ),
    );
    // Continue with navigation
    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() {
        _currentIndex = targetIndex;
        _hasError = false;
      });
      final route = _routes[targetIndex];
      _webViewController.loadRequest(Uri.parse('$baseUrl${route.path}'));
      _lastActivityTime = DateTime.now();
    });
  }

  void _retryCurrentPage() {
    setState(() {
      _hasError = false;
    });
    final route = _routes[_currentIndex];
    _webViewController.loadRequest(Uri.parse('$baseUrl${route.path}'));
  }

  void _openMicrosoft() {
    // Switch to home tab if on NFC
    if (_currentIndex == 4) {
      setState(() {
        _currentIndex = 0;
      });
    }

    setState(() {
      _hasError = false;
    });

    // Load Microsoft website
    _webViewController.loadRequest(
      Uri.parse('https://www.microsoft.com/en-lk/?msockid=1014768bdd6567b02f3460fddc9866d8'),
    );
    _lastActivityTime = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_canGoBack,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop && _canGoBack) {
          await _webViewController.goBack();
          await _updateNavigationState();
        }
      },
      child: Scaffold(
        backgroundColor: BrandTheme.keyLight,
        body: Stack(
          children: [
            // Show NFC Scanner when NFC tab is selected
            if (_currentIndex == 4)
              const NfcScanScreen(),

            // WebView (hidden when NFC is active)
            if (_currentIndex != 4 && !_hasError)
              WebViewWidget(controller: _webViewController),

            // Error State
            if (_currentIndex != 4 && _hasError)
              Container(
                color: BrandTheme.keyLight,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_off_rounded,
                          size: 80,
                          color: BrandTheme.shadowGrey,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Unable to Load',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: BrandTheme.keyDark,
                            fontFamily: BrandTheme.brandFont,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage.isNotEmpty
                              ? _errorMessage
                              : 'Please check your internet connection',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: BrandTheme.shadowGrey,
                            fontFamily: BrandTheme.brandFont,
                          ),
                        ),
                        const SizedBox(height: 32),
                        ElevatedButton.icon(
                          onPressed: _retryCurrentPage,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: BrandTheme.brandBg,
                            foregroundColor: BrandTheme.keyLight,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Loading Indicator (not shown for NFC)
            if (_currentIndex != 4 && _isLoading && !_hasError)
              Container(
                color: BrandTheme.keyLight,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          BrandTheme.brandBg,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Loading...',
                        style: TextStyle(
                          color: BrandTheme.shadowGrey,
                          fontSize: 16,
                          fontFamily: BrandTheme.brandFont,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This may take a moment',
                        style: TextStyle(
                          color: BrandTheme.shadowGrey.withValues(alpha: 0.7),
                          fontSize: 14,
                          fontFamily: BrandTheme.brandFont,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),

        // Floating Action Button
        floatingActionButton: FloatingActionButton(
          onPressed: _openMicrosoft,
          backgroundColor: BrandTheme.brandBg,
          tooltip: 'Go to Microsoft',
          child: Icon(
            Icons.business,
            color: BrandTheme.keyLight,
          ),
        ),

        // Bottom Navigation Bar
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: _navigateToRoute,
          selectedItemColor: BrandTheme.brandBg,
          unselectedItemColor: BrandTheme.shadowGrey,
          selectedLabelStyle: TextStyle(
            fontFamily: BrandTheme.brandFont,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: TextStyle(
            fontFamily: BrandTheme.brandFont,
          ),
          items: _routes.map((route) {
            return BottomNavigationBarItem(
              icon: Icon(route.icon),
              label: route.label,
            );
          }).toList(),
        ),
      ),
    );
  }
}
