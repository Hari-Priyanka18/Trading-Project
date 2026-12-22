import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../models/registration_data.dart';
import '../widgets/registration_stepper.dart';

class RegStep4Complete extends StatelessWidget {
  final RegistrationData data;
  final VoidCallback onGoToDashboard;
  final VoidCallback onViewApplicationStatus;
  final VoidCallback onSignIn;

  const RegStep4Complete({
    super.key,
    required this.data,
    required this.onGoToDashboard,
    required this.onViewApplicationStatus,
    required this.onSignIn,
  });

  String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final d = now.day.toString().padLeft(2, '0');
    return '$d ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final submittedDate = _todayLabel();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: onSignIn,
              child: RichText(
                text: const TextSpan(
                  text: 'Already have an account? ',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  children: [
                    TextSpan(
                      text: 'Sign In',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blueLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const RegistrationStepper(activeStep: 5),
          const SizedBox(height: 28),

          // Success Checkmark with decorative confetti dots
          Center(
            child: SizedBox(
              width: 150,
              height: 110,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  _confettiDot(top: 10, left: 26, color: AppColors.blueLight, angle: 0.5, w: 9, h: 4),
                  _confettiDot(top: 2, right: 34, color: AppColors.blueLight, angle: -0.6, w: 8, h: 4),
                  _confettiDot(top: 32, left: 10, color: AppColors.stockAmber, angle: 0.2, w: 8, h: 4),
                  _confettiDot(top: 24, right: 12, color: AppColors.stockGreen, angle: 0.9, w: 9, h: 4),
                  _confettiDot(bottom: 22, left: 16, color: AppColors.stockGreen, angle: -0.5, w: 8, h: 4),
                  _confettiDot(bottom: 18, right: 20, color: AppColors.stockAmber, angle: 0.4, w: 9, h: 4),
                  _confettiDot(bottom: 4, left: 46, color: AppColors.primaryBlue, angle: 1.0, w: 6, h: 4),
                  _confettiDot(bottom: 2, right: 42, color: AppColors.stockTeal, angle: -0.8, w: 8, h: 4),
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: AppColors.stockGreenBg,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        color: AppColors.stockGreenLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 38,
                        color: AppColors.greenDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            'Account Created Successfully!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.navyDark,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Thank you for joining Atirath Group.\nYour account has been created and your details have been submitted successfully.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),

          // KYC Under Review Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.amberLightSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.stockAmberBorder, width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.stockAmberBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.access_time_rounded,
                        size: 24,
                        color: AppColors.deepAmber,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'KYC Under Review',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navyDark,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Your KYC documents have been submitted and are currently under review by our team. This usually takes 1-2 business days.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.navyText,
                              height: 1.35,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'You will receive an email and SMS notification once your KYC is approved.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 3-stage mini timeline
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildTimelineNode(
                        index: 0,
                        title: 'Submitted',
                        subtitle: submittedDate,
                        state: _TimelineState.done,
                      ),
                    ),
                    Expanded(
                      child: _buildTimelineNode(
                        index: 1,
                        title: 'Under Review',
                        subtitle: 'In Progress',
                        state: _TimelineState.current,
                      ),
                    ),
                    Expanded(
                      child: _buildTimelineNode(
                        index: 2,
                        title: 'Approved',
                        subtitle: 'Pending',
                        state: _TimelineState.pending,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Info Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.stockBlueBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.bannerBorder, width: 1),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_rounded,
                  size: 20,
                  color: AppColors.blueLight,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'You can explore limited features of the platform while your KYC is under review.\nFull access will be enabled after KYC approval.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.navyText,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Action Buttons: Go to Dashboard | View Application Status
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: onGoToDashboard,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryBlue,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      side: const BorderSide(color: AppColors.blueLight, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Go to Dashboard',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: onViewApplicationStatus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.description_outlined, size: 16),
                          SizedBox(width: 6),
                          Text(
                            'View Application Status',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _confettiDot({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required Color color,
    required double angle,
    required double w,
    required double h,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineNode({
    required int index,
    required String title,
    required String subtitle,
    required _TimelineState state,
  }) {
    final Color leftLine = index == 0
        ? Colors.transparent
        : (index == 1 ? AppColors.stockAmberBorder : AppColors.slateBorderLight);
    final Color rightLine = index == 2
        ? Colors.transparent
        : (index == 0 ? AppColors.stockAmberBorder : AppColors.slateBorderLight);

    Widget dot;
    switch (state) {
      case _TimelineState.done:
        dot = Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: AppColors.deepAmber,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, size: 13, color: Colors.white),
        );
      case _TimelineState.current:
        dot = Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.stockAmber, width: 2.2),
          ),
        );
      case _TimelineState.pending:
        dot = Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.slateBorder, width: 2),
          ),
        );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Container(height: 2, color: leftLine)),
            dot,
            Expanded(child: Container(height: 2, color: rightLine)),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight:
                  state == _TimelineState.pending ? FontWeight.w500 : FontWeight.w700,
              color: state == _TimelineState.pending
                  ? AppColors.textSecondary
                  : AppColors.navyDark,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

enum _TimelineState { done, current, pending }
