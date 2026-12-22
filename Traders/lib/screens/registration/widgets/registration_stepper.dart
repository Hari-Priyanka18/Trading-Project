import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';

/// 4-step numbered horizontal stepper matching the Create Your Account screens:
/// 1: Basic Details, 2: Verification, 3: KYC, 4: Complete.
class RegistrationStepper extends StatelessWidget {
  /// 1-based active step (1..4). Pass 5 when all 4 steps are completed.
  final int activeStep;

  const RegistrationStepper({
    super.key,
    required this.activeStep,
  });

  static const List<String> _labels = [
    'Basic Details',
    'Verification',
    'KYC',
    'Complete',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < _labels.length; i++)
          Expanded(
            child: _buildStepNode(
              index: i,
              stepNumber: i + 1,
              label: _labels[i],
            ),
          ),
      ],
    );
  }

  Widget _buildStepNode({
    required int index,
    required int stepNumber,
    required String label,
  }) {
    final bool isCompleted = stepNumber < activeStep;
    final bool isActive = stepNumber == activeStep;

    final Color circleColor = (isCompleted || isActive)
        ? AppColors.blueLight
        : AppColors.grayLightBg;
    final Color textColor = (isCompleted || isActive)
        ? AppColors.blueLight
        : AppColors.textSlate;

    final Color leftLineColor = index == 0
        ? Colors.transparent
        : (stepNumber <= activeStep
            ? AppColors.blueLight
            : AppColors.slateBorderLight);
    final Color rightLineColor = index == _labels.length - 1
        ? Colors.transparent
        : (stepNumber < activeStep
            ? AppColors.blueLight
            : AppColors.slateBorderLight);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Container(height: 2, color: leftLineColor)),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: isCompleted
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.white,
                    )
                  : Text(
                      '$stepNumber',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isActive ? Colors.white : AppColors.textSlate,
                      ),
                    ),
            ),
            Expanded(child: Container(height: 2, color: rightLineColor)),
          ],
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}
