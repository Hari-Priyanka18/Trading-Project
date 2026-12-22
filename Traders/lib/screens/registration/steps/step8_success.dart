import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../models/registration_data.dart';

class Step8Success extends StatelessWidget {
  final RegistrationData data;
  final VoidCallback onGoToDashboard;
  final VoidCallback? onSignIn;

  const Step8Success({
    super.key,
    required this.data,
    required this.onGoToDashboard,
    this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = data.fullName.trim().isNotEmpty ? data.fullName.trim() : 'Valued Trader';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),

          // Large Green Success Badge
          Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.stockGreenVibrant,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 46,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title: Account Created!
          const Text(
            'Account Created!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),

          // Personalized Welcome
          Text(
            'Welcome, $displayName!\nYour internal trading account is successfully registered.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 20),

          // Registered Account Details Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderBlueAccent, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.badge_rounded, size: 18, color: AppColors.primaryBlue),
                    SizedBox(width: 8),
                    Text(
                      'Your Registered Credentials',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: AppColors.borderLight),
                const SizedBox(height: 10),
                _buildDetailRow('Name', data.fullName.isNotEmpty ? data.fullName : '—'),
                const SizedBox(height: 6),
                _buildDetailRow('Mobile', data.formattedMobile),
                const SizedBox(height: 6),
                _buildDetailRow('Email', data.emailAddress.isNotEmpty ? data.emailAddress : '—'),
                if (data.panNumber.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _buildDetailRow('PAN', data.panNumber),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Verified Checklist Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderGray, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSuccessRow('Account Created'),
                const SizedBox(height: 10),
                _buildSuccessRow('Mobile Verified'),
                const SizedBox(height: 10),
                _buildSuccessRow('Email Verified'),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Primary: Sign In with Registered Account
          if (onSignIn != null) ...[
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: onSignIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.login_rounded, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Sign In with Account',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Go to Dashboard Button
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: onGoToDashboard,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryBlue,
                side: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Go to Dashboard',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            color: AppColors.navyText,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessRow(String label) {
    return Row(
      children: [
        const Icon(
          Icons.check_circle,
          color: AppColors.stockGreenVibrant,
          size: 20,
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.navyText,
          ),
        ),
      ],
    );
  }
}
