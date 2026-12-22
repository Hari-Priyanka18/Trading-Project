import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../widgets/brand_logo.dart';
import '../widgets/custom_button.dart';
import '../widgets/footer_text.dart';
import 'biometric_setup_screen.dart';
import 'main_navigation_shell.dart';

class VerificationScreen extends StatefulWidget {
  final String contactInfo;

  const VerificationScreen({
    super.key,
    this.contactInfo = '+91 98765 43210',
  });

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  bool _isLoading = false;

  void _proceedToDashboard() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final alreadyPrompted = prefs.getBool('auth_biometric_first_time_prompted') ?? false;
    final isBioEnabled = AuthService.instance.isBiometricEnabled ||
        (prefs.getBool('auth_biometric_enabled') ?? false);

    // After logging in with details, prompt to enable biometric ONLY the first time
    if (!isBioEnabled && !alreadyPrompted) {
      await prefs.setBool('auth_biometric_first_time_prompted', true);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const BiometricSetupScreen(isFromSettings: false),
        ),
        (route) => false,
      );
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const MainNavigationShell(initialIndex: 0),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              // Brand Logo
              const BrandLogo(height: 90),
              const SizedBox(height: 20),

              // Animated Check Icon
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.stockGreenVibrant,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title: Identity & Security Verified
              const Text(
                'Verification Confirmed',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyText,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your credentials and internal trading authorization have been validated.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),

              // Verification Checklist Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.offWhiteSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtitle, width: 1.2),
                ),
                child: Column(
                  children: [
                    _buildVerificationRow(
                      'Corporate Identity',
                      'Atirath Group Employee Verified',
                      Icons.badge_outlined,
                    ),
                    const Divider(height: 20, color: AppColors.borderCard),
                    _buildVerificationRow(
                      'Internal Share Custody',
                      'Demat Ledger Account Active',
                      Icons.account_balance_outlined,
                    ),
                    const Divider(height: 20, color: AppColors.borderCard),
                    _buildVerificationRow(
                      'OTP 2FA Security',
                      'Device Session Authorized',
                      Icons.shield_outlined,
                    ),
                    const Divider(height: 20, color: AppColors.borderCard),
                    _buildVerificationRow(
                      'KYC Compliance',
                      'Tier-1 Trading Desk Eligible',
                      Icons.verified_outlined,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),

              // Proceed to Home Dashboard
              PrimaryPillButton(
                text: 'Enter Home Dashboard',
                isLoading: _isLoading,
                onPressed: _proceedToDashboard,
              ),
              const SizedBox(height: 20),

              // Footer
              const FooterText(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationRow(String title, String subtitle, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: AppColors.stockGreenLight,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check,
            color: AppColors.stockGreen,
            size: 16,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
