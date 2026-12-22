import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../widgets/brand_logo.dart';
import '../widgets/custom_button.dart';
import '../widgets/feature_pill.dart';
import '../widgets/footer_text.dart';
import 'sign_in_screen.dart';
import 'registration/registration_flow_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToSignIn() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignInScreen()),
    );
  }

  void _navigateToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegistrationFlowScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight = constraints.maxHeight;
                final isCompact = availableHeight < 680;

                final topSpacing = isCompact ? 16.0 : (availableHeight * 0.035).clamp(24.0, 38.0);
                final logoHeight = isCompact ? 72.0 : (availableHeight * 0.115).clamp(80.0, 102.0);
                final carouselHeight = isCompact ? 195.0 : (availableHeight * 0.26).clamp(220.0, 250.0);

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: availableHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: topSpacing),

                            // Brand Logo
                            Center(
                              child: Image.asset(
                                'assets/images/onboarding_logo.png',
                                height: logoHeight,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                                errorBuilder: (context, error, stackTrace) {
                                  return BrandLogo(height: logoHeight + 20);
                                },
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Hero title with styling (matching Platform's signature deep navy color)
                            Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Internal Share Trading Platform',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.navyDark,
                                    fontFamily: 'Inter',
                                    height: 1.25,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                            ),

                            // Flexible space before Feature Pills
                            const Spacer(flex: 2),
                            const SizedBox(height: 14),

                            // 4 Pills Features
                            const FeaturePillsRow(
                              items: [
                                FeatureItemData(
                                  icon: Icons.groups_outlined,
                                  title: 'Trade within\nGroup Companies',
                                  iconColor: AppColors.iconBlue,
                                  bgColor: AppColors.iconBgBlue,
                                ),
                                FeatureItemData(
                                  icon: Icons.verified_user_outlined,
                                  title: 'Secure &\nCompliant',
                                  iconColor: AppColors.iconBlue,
                                  bgColor: AppColors.iconBgBlue,
                                ),
                                FeatureItemData(
                                  icon: Icons.trending_up,
                                  title: 'Unlock\nLong-term Value',
                                  iconColor: AppColors.iconBlue,
                                  bgColor: AppColors.iconBgBlue,
                                ),
                                FeatureItemData(
                                  icon: Icons.eco_outlined,
                                  title: 'Build a Stronger\nEcosystem',
                                  iconColor: AppColors.iconBlue,
                                  bgColor: AppColors.iconBgBlue,
                                ),
                              ],
                            ),

                            // Flexible space before Carousel
                            const Spacer(flex: 2),
                            const SizedBox(height: 12),

                            // Hero Image Carousel (3 slides)
                            SizedBox(
                              height: carouselHeight,
                              child: PageView.builder(
                                controller: _pageController,
                                itemCount: 3,
                                onPageChanged: (index) {
                                  setState(() => _currentPage = index);
                                },
                                itemBuilder: (context, index) {
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: Image.asset(
                                      'assets/images/onboarding_hero.png',
                                      width: double.infinity,
                                      height: carouselHeight,
                                      fit: BoxFit.fill,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Page Indicator Dots
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(3, (index) {
                                final isActive = index == _currentPage;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  width: isActive ? 22 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? AppColors.primaryBlue
                                        : AppColors.dotInactive,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                );
                              }),
                            ),

                            // Flexible space before Action Buttons
                            const Spacer(flex: 3),
                            const SizedBox(height: 16),

                            // Get Started Button
                            PrimaryPillButton(
                              text: 'Get Started',
                              onPressed: _navigateToRegister,
                            ),
                            const SizedBox(height: 12),

                            // I already have an account Button
                            SecondaryPillButton(
                              text: 'I already have an account',
                              onPressed: _navigateToSignIn,
                            ),
                            const SizedBox(height: 12),

                            // Footer
                            const FooterText(
                              padding: EdgeInsets.symmetric(vertical: 4.0),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
