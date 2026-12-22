import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../models/registration_data.dart';
import '../../../widgets/registration_inputs.dart';

class Step4Photo extends StatefulWidget {
  final RegistrationData data;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const Step4Photo({
    super.key,
    required this.data,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<Step4Photo> createState() => _Step4PhotoState();
}

class _Step4PhotoState extends State<Step4Photo> {
  bool _hasPhoto = false;

  void _togglePhoto() {
    setState(() {
      _hasPhoto = !_hasPhoto;
      widget.data.profilePhotoPath = _hasPhoto ? 'assets/images/avatar.png' : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 14),
          const Text(
            'Profile Photo (Optional)',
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
            'Add a profile photo to personalize\nyour account.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 36),

          // Circular Upload Area
          Center(
            child: GestureDetector(
              onTap: _togglePhoto,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.metricCardBgBlue,
                  border: Border.all(
                    color: AppColors.avatarBorder,
                    width: 1.5,
                  ),
                ),
                child: _hasPhoto
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 154,
                            height: 154,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryBlue,
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 80,
                              color: Colors.white,
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primaryBlue,
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              color: AppColors.primaryBlue,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Tap to upload',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'JPG, PNG (Max 5 MB)',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSubdued,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Skip for now button
          Center(
            child: TextButton(
              onPressed: widget.onNext,
              child: const Text(
                'Skip for now',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Nav Row: Back & Next
          RegistrationNavRow(
            onBack: widget.onBack,
            onNext: widget.onNext,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
