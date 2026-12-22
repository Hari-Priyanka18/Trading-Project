import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../widgets/brand_logo.dart';
import '../widgets/feature_pill.dart';
import '../widgets/splash_wave_painter.dart';
import 'sign_in_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _fadeController.forward();

    // Auto-transition to login screen after 3 seconds
    _timer = Timer(const Duration(milliseconds: 3200), _navigateToNext);
  }

  void _navigateToNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SignInScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        onTap: _navigateToNext, // Tap anywhere to proceed
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.white,
                  AppColors.offWhiteSurface,
                  AppColors.blueSubtleSurface,
                ],
                stops: [0.0, 0.4, 0.75],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Upper Centered Section: Perfectly centered Logo, Titles, Feature Pills & Loader
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20.0,
                            vertical: 16.0,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Perfectly Centered Company Logo with High-Res Emblem
                              const Center(
                                child: BrandLogo(
                                  height: 140,
                                  showUnderline: true,
                                ),
                              ),
                              const SizedBox(height: 22),

                              // Platform Main Heading
                              const Text(
                                'Internal Share Trading Platform',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navyText,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 6),

                              // Subtitle Tagline
                              const Text(
                                'Own. Trade. Grow. Together.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 30),

                              // 4 Feature Pills with Vertical Dividers
                              const FeaturePillsRow(
                                showDividers: true,
                                items: [
                                  FeatureItemData(
                                    icon: Icons.groups_outlined,
                                    title: 'Group\nCompanies',
                                    iconColor: AppColors.blueVibrant,
                                    bgColor: AppColors.blueSoftBg,
                                  ),
                                  FeatureItemData(
                                    icon: Icons.trending_up_rounded,
                                    title: 'Internal\nTrading',
                                    iconColor: AppColors.stockGreen,
                                    bgColor: AppColors.mintGreenSoftBg,
                                  ),
                                  FeatureItemData(
                                    icon: Icons.verified_user_outlined,
                                    title: 'Controlled\nAccess',
                                    iconColor: AppColors.stockPurple,
                                    bgColor: AppColors.purpleSoftTint,
                                  ),
                                  FeatureItemData(
                                    icon: Icons.eco_outlined,
                                    title: 'Long-term\nValue',
                                    iconColor: AppColors.emeraldGreen,
                                    bgColor: AppColors.mintGreenLightBg,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 34),

                              // Live Flutter Animated Loading Spinner
                              const Center(
                                child: SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3.2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.blueAccent,
                                    ),
                                    backgroundColor: AppColors.borderSplash,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Loading text
                              const Center(
                                child: Text(
                                  'Loading...',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Bottom Wave Section: Custom Painted Waves with Ecosystem Slogan
                  SizedBox(
                    height: 190,
                    width: double.infinity,
                    child: CustomPaint(
                      size: const Size(double.infinity, 190),
                      painter: SplashWavePainter(),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 22.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'BUILDING SUSTAINABLE VALUE',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 2.8,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'WITHIN OUR ECOSYSTEM',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.85),
                                  letterSpacing: 2.6,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Dual Color Accent Bar (Blue left, Red right)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 24,
                                    height: 2.2,
                                    decoration: const BoxDecoration(
                                      color: AppColors.blueAccent,
                                      borderRadius: BorderRadius.horizontal(
                                        left: Radius.circular(2),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 24,
                                    height: 2.2,
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryRed,
                                      borderRadius: BorderRadius.horizontal(
                                        right: Radius.circular(2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
