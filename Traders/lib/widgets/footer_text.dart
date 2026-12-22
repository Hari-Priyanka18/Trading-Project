import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class FooterText extends StatelessWidget {
  final Color? color;
  final EdgeInsetsGeometry? padding;

  const FooterText({super.key, this.color, this.padding});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(vertical: 16.0),
      child: Text(
        'Private   |   Secure   |   Transparent   |   Together',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: color ?? AppColors.textMuted,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
