import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/service_locator.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../presentation/theme/brand_theme.dart';
import '../../../../presentation/navigation/app_router.dart';

/// Onboarding screen with carousel - Based on reference app's InitLoadingPageView
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final CarouselSliderController _carouselController = CarouselSliderController();
  int _currentIndex = 0;

  final List<OnboardingData> _slides = [
    OnboardingData(
      title: 'Follow',
      subtitle: 'businesses to unlock',
      highlight: 'exclusive rewards',
      image: 'assets/images/onboarding/slide1.png',
    ),
    OnboardingData(
      title: 'Bag the',
      subtitle: 'hottest deals as they drop.',
      highlight: 'Use them when you\'re ready',
      image: 'assets/images/onboarding/slide2.png',
    ),
    OnboardingData(
      title: 'Discover other',
      subtitle: 'amazing businesses',
      highlight: 'rewarding customers',
      image: 'assets/images/onboarding/slide3.png',
    ),
  ];

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onGetStarted() async {
    final storageService = getIt<StorageService>();
    await storageService.setOnboardingCompleted(true);

    if (mounted) {
      context.go(AppRouter.loginWelcome);
    }
  }

  void _nextSlide() {
    if (_currentIndex < _slides.length - 1) {
      _carouselController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _onGetStarted();
    }
  }

  void _previousSlide() {
    if (_currentIndex > 0) {
      _carouselController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipToLogin() async {
    final storageService = getIt<StorageService>();
    await storageService.setOnboardingCompleted(true);

    if (mounted) {
      context.go(AppRouter.loginWelcome);
    }
  }

  void _skipToDashboard() async {
    final storageService = getIt<StorageService>();
    await storageService.setOnboardingCompleted(true);

    if (mounted) {
      context.go(AppRouter.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: BrandTheme.keyLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Skip Button
          TextButton(
            onPressed: _skipToDashboard,
            child: Text(
              'Skip',
              style: TextStyle(
                color: BrandTheme.brandBg,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: BrandTheme.brandFont,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Carousel
            CarouselSlider(
              carouselController: _carouselController,
              options: CarouselOptions(
                height: size.height,
                viewportFraction: 1.0,
                enableInfiniteScroll: false,
                onPageChanged: (index, reason) => _onPageChanged(index),
              ),
              items: _slides.map((slide) {
                return _buildSlide(slide, size);
              }).toList(),
            ),

            // Page Indicators
            Positioned(
              bottom: size.height / 5,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _slides.asMap().entries.map((entry) {
                  return Container(
                    width: _currentIndex == entry.key ? 24.0 : 8.0,
                    height: 8.0,
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4.0),
                      color: _currentIndex == entry.key
                          ? BrandTheme.brandBg
                          : BrandTheme.shadwoAsh,
                    ),
                  );
                }).toList(),
              ),
            ),

            // Navigation Buttons
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Previous Button
                    if (_currentIndex > 0)
                      IconButton(
                        onPressed: _previousSlide,
                        icon: CircleAvatar(
                          backgroundColor: BrandTheme.brandBg,
                          child: Icon(
                            Icons.arrow_back_ios_new,
                            color: BrandTheme.keyLight,
                            size: 20,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 48),

                    // Next/Get Started Button
                    ElevatedButton(
                      onPressed: _nextSlide,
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
                      child: Text(
                        _currentIndex == _slides.length - 1
                            ? 'Get Started'
                            : 'Next',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: BrandTheme.brandFont,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide(OnboardingData data, Size size) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 50),

          // Image
          Container(
            padding: const EdgeInsets.fromLTRB(32.0, 48.0, 32.0, 16.0),
            child: Container(
              height: size.height / 4,
              decoration: BoxDecoration(
                color: BrandTheme.shadwoAsh.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Icon(
                  Icons.image,
                  size: 80,
                  color: BrandTheme.shadowGrey,
                ),
              ),
            ),
          ),

          const SizedBox(height: 40),

          // Text Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${data.title} ',
                    style: TextStyle(
                      color: BrandTheme.keyDark,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      fontFamily: BrandTheme.brandFont,
                    ),
                  ),
                  TextSpan(
                    text: '${data.subtitle}\n',
                    style: TextStyle(
                      color: BrandTheme.keyDark,
                      fontSize: 28,
                      fontWeight: FontWeight.normal,
                      fontFamily: BrandTheme.brandFont,
                    ),
                  ),
                  TextSpan(
                    text: data.highlight,
                    style: TextStyle(
                      color: BrandTheme.keyDark,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      fontFamily: BrandTheme.brandFont,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Onboarding data model
class OnboardingData {
  final String title;
  final String subtitle;
  final String highlight;
  final String image;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.highlight,
    required this.image,
  });
}
