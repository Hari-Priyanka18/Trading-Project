import 'package:flutter/material.dart';
import 'package:traders/core/app_colors.dart';

class BrandLogo extends StatelessWidget {
  final double height;
  final bool showUnderline;

  const BrandLogo({
    super.key,
    this.height = 110,
    this.showUnderline = true,
  });

  @override
  Widget build(BuildContext context) {
    final emblemHeight = height * 0.62;
    final fontSizeTitle = (height * 0.16).clamp(16.0, 24.0);
    final fontSizeSub = (height * 0.09).clamp(10.0, 14.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Centered crisp Company Emblem
        Center(
          child: Image.asset(
            'assets/images/company_logo.png',
            height: emblemHeight,
            width: emblemHeight,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: emblemHeight,
                height: emblemHeight,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryBlue,
                ),
                child: const Icon(Icons.change_history, color: Colors.white, size: 36),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // ATIRATH Brand Name
        Text(
          'ATIRATH',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fontSizeTitle,
            fontWeight: FontWeight.w900,
            letterSpacing: 4.2,
            color: AppColors.navyText,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 2),
        // GROUP
        Text(
          'GROUP',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: fontSizeSub,
            fontWeight: FontWeight.w700,
            letterSpacing: 6.5,
            color: AppColors.navyText,
            fontFamily: 'Inter',
          ),
        ),
        if (showUnderline) ...[
          const SizedBox(height: 6),
          // Dual color accent bar (Blue on left, Red on right)
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 24,
                height: 2.2,
                decoration: const BoxDecoration(
                  color: AppColors.blueAccent,
                  borderRadius: BorderRadius.horizontal(left: Radius.circular(2)),
                ),
              ),
              Container(
                width: 24,
                height: 2.2,
                decoration: const BoxDecoration(
                  color: AppColors.primaryRed,
                  borderRadius: BorderRadius.horizontal(right: Radius.circular(2)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
