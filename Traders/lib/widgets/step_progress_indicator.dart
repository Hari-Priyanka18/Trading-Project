import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class StepProgressIndicator extends StatelessWidget {
  final int currentStep; // 0 to 8
  final int totalSteps;  // e.g. 7 or 8

  const StepProgressIndicator({
    super.key,
    required this.currentStep,
    this.totalSteps = 7,
  });

  @override
  Widget build(BuildContext context) {
    if (currentStep == 0) {
      // Screen 1: Rounded dots indicator
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 18,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 4),
          for (int i = 0; i < 3; i++) ...[
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.progressTrack,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (i < 2) const SizedBox(width: 4),
          ],
        ],
      );
    }

    if (currentStep >= 8) {
      // Screen 9: Completed or omitted
      return const SizedBox.shrink();
    }

    // Step 1 to 7: Progress track
    final progress = (currentStep / totalSteps).clamp(0.12, 1.0);

    return Container(
      width: 140,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.borderCard,
        borderRadius: BorderRadius.circular(2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                width: constraints.maxWidth * progress,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
