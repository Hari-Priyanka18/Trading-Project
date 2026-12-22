import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../services/biometric_service.dart';
import '../widgets/brand_logo.dart';
import 'main_navigation_shell.dart';
import 'sign_in_screen.dart';

class BiometricSetupScreen extends StatefulWidget {
  final bool isFromRegistration;
  final bool isFromSettings;

  const BiometricSetupScreen({
    super.key,
    this.isFromRegistration = false,
    this.isFromSettings = false,
  });

  @override
  State<BiometricSetupScreen> createState() => _BiometricSetupScreenState();
}

class _BiometricSetupScreenState extends State<BiometricSetupScreen> {
  bool _isAuthenticating = false;

  void _onEnableBiometrics() async {
    setState(() => _isAuthenticating = true);

    final bioResult = await BiometricService.instance.authenticate(
      reason: 'Touch the fingerprint sensor or look at the camera to verify your identity',
    );

    if (!mounted) return;
    setState(() => _isAuthenticating = false);

    if (!bioResult.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bioResult.message ?? 'Biometric verification failed.'),
          backgroundColor: AppColors.stockRed,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    // Enable biometric login and persist with backend auth session
    await AuthService.instance.enableBiometric();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auth_biometric_first_time_prompted', true);
    if (AuthService.instance.isAuthenticated) {
      AuthService.instance.fetchProfile();
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Biometric authentication enabled successfully!'),
        backgroundColor: AppColors.forestGreen,
        duration: Duration(seconds: 2),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    if (widget.isFromSettings) {
      Navigator.of(context).pop(true);
    } else if (AuthService.instance.isAuthenticated) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const MainNavigationShell(),
        ),
        (route) => false,
      );
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const SignInScreen(),
        ),
        (route) => false,
      );
    }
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
                final logoHeight = (availableHeight * 0.12).clamp(84.0, 106.0);
                final fpOuterSize = (availableHeight * 0.15).clamp(112.0, 130.0);
                final fpInnerSize = fpOuterSize * 0.76;
                final fpIconSize = fpOuterSize * 0.48;

                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: availableHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Spacer(flex: 1),

                            // 1) First Logo (Enlarged prominent size)
                            Center(
                              child: Image.asset(
                                'assets/images/onboarding_logo.png',
                                height: logoHeight,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                                errorBuilder: (context, error, stackTrace) {
                                  return BrandLogo(
                                    height: logoHeight + 20,
                                    showUnderline: true,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 8),

                            // 2) Set Up Biometric Login
                            const Text(
                              'Set Up Biometric Login',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navyText,
                                letterSpacing: -0.3,
                              ),
                            ),

                            const Spacer(flex: 1),
                            const SizedBox(height: 6),

                            // 3) Fingerprint Image (Properly centered & enlarged) & Content Underneath
                            Center(
                              child: Container(
                                width: fpOuterSize,
                                height: fpOuterSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.bannerBg,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.blueVibrant.withValues(alpha: 0.08),
                                      blurRadius: 24,
                                      spreadRadius: 6,
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  width: fpInnerSize,
                                  height: fpInnerSize,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.blueTintLight,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.fingerprint,
                                    size: fpIconSize,
                                    color: AppColors.blueVibrant,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Use your fingerprint or face ID',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navyText,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'to securely access your account',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textSecondary,
                              ),
                            ),

                            const Spacer(flex: 1),
                            const SizedBox(height: 6),

                            // 4) Enable Biometric Content
                            const Text(
                              'Enable biometric authentication for a faster,\nsafer and more convenient login experience.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textSecondary,
                                height: 1.35,
                              ),
                            ),

                            const Spacer(flex: 1),
                            const SizedBox(height: 6),

                            // 5) Icon on Top and Name Below in One Row (Increased size & font)
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.scaffoldAlt,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.divider,
                                  width: 1,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10.0,
                                vertical: 12.0,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _buildBenefitItem(
                                      icon: Icons.shield_outlined,
                                      title: 'Secure Access',
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 38,
                                    color: AppColors.divider,
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                  ),
                                  Expanded(
                                    child: _buildBenefitItem(
                                      icon: Icons.bolt_rounded,
                                      title: 'Faster Login',
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 38,
                                    color: AppColors.divider,
                                    margin: const EdgeInsets.symmetric(horizontal: 4),
                                  ),
                                  Expanded(
                                    child: _buildBenefitItem(
                                      icon: Icons.lock_outline_rounded,
                                      title: 'Your Privacy',
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Spacer(flex: 1),
                            const SizedBox(height: 8),

                            // 6) 2 Buttons and Content Below
                            // Primary Button: Enable Biometric Login
                            SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _isAuthenticating ? null : _onEnableBiometrics,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryBlue,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Text(
                                        'Enable Biometric Login',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Bottom Note (Allows user to skip/continue to dashboard)
                            GestureDetector(
                              onTap: () async {
                                final nav = Navigator.of(context);
                                final isSettings = widget.isFromSettings;
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.setBool('auth_biometric_first_time_prompted', true);
                                if (!mounted) return;
                                if (isSettings) {
                                  nav.pop(false);
                                } else if (AuthService.instance.isAuthenticated) {
                                  nav.pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (_) => const MainNavigationShell(),
                                    ),
                                    (route) => false,
                                  );
                                } else {
                                  nav.pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (_) => const SignInScreen(),
                                    ),
                                    (route) => false,
                                  );
                                }
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 4.0),
                                child: Text(
                                  'You can enable this later from Settings.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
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

  Widget _buildBenefitItem({
    required IconData icon,
    required String title,
  }) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.softBlueSurface,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 20,
                color: AppColors.blueVibrant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.navySurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
