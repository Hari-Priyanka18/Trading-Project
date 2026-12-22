import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../models/registration_data.dart';
import '../../../widgets/registration_inputs.dart';

class Step5Summary extends StatelessWidget {
  final RegistrationData data;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onEditDetails;

  const Step5Summary({
    super.key,
    required this.data,
    required this.onNext,
    required this.onBack,
    required this.onEditDetails,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 14),
          const Text(
            'Account Summary',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Please review your details before\ncreating your account.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 24),

          // Summary Details Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.graySubtle, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildDetailRow(
                  icon: Icons.person_outline,
                  label: 'Full Name',
                  value: data.fullName.isNotEmpty ? data.fullName : '-',
                ),
                const Divider(height: 18, thickness: 1, color: AppColors.grayLightBg),
                _buildDetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date of Birth',
                  value: data.dateOfBirth.isNotEmpty ? data.dateOfBirth : '-',
                ),
                const Divider(height: 18, thickness: 1, color: AppColors.grayLightBg),
                _buildDetailRow(
                  icon: Icons.credit_card_outlined,
                  label: 'PAN Number',
                  value: data.panNumber.isNotEmpty ? data.panNumber : '-',
                ),
                const Divider(height: 18, thickness: 1, color: AppColors.grayLightBg),
                _buildDetailRow(
                  icon: Icons.phone_outlined,
                  label: 'Mobile Number',
                  value: data.formattedMobile.isNotEmpty
                      ? data.formattedMobile
                      : '-',
                ),
                const Divider(height: 18, thickness: 1, color: AppColors.grayLightBg),
                _buildDetailRow(
                  icon: Icons.mail_outline,
                  label: 'Email Address',
                  value: data.emailAddress.isNotEmpty
                      ? data.emailAddress
                      : '-',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Edit Details Button
          Center(
            child: OutlinedButton.icon(
              onPressed: onEditDetails,
              icon: const Icon(Icons.edit_outlined, size: 16, color: AppColors.primaryBlue),
              label: const Text(
                'Edit Details',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.borderCardLight, width: 1.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                backgroundColor: AppColors.scaffoldLight,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Nav Row: Back & Create Account
          RegistrationNavRow(
            onBack: onBack,
            onNext: onNext,
            nextText: 'Create Account',
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSubdued),
        const SizedBox(width: 10),
        SizedBox(
          width: 105,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textNavySecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.navyText,
            ),
          ),
        ),
      ],
    );
  }
}
