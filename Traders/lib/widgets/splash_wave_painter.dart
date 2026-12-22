import 'package:flutter/material.dart';
import 'package:traders/core/app_colors.dart';

class SplashWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Subtle City Skyline Silhouettes in background
    _paintCitySkyline(canvas, size);

    // 2. Light translucent blue wave layer
    final lightBluePaint = Paint()
      ..color = AppColors.blueWave.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    final lightPath = Path()
      ..moveTo(0, h * 0.28)
      ..cubicTo(w * 0.25, h * 0.42, w * 0.55, h * 0.50, w, h * 0.26)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(lightPath, lightBluePaint);

    // 3. Vibrant Royal Blue Wave Layer
    final royalBluePaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.primaryBlue, AppColors.blueVibrant, AppColors.blueDeep],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, h * 0.30, w, h * 0.70))
      ..style = PaintingStyle.fill;
    final royalPath = Path()
      ..moveTo(0, h * 0.38)
      ..cubicTo(w * 0.22, h * 0.52, w * 0.52, h * 0.62, w, h * 0.36)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(royalPath, royalBluePaint);

    // 4. Red Accent Ribbon Wave on the right
    final redPaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.primaryRed, AppColors.redCrimson],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(w * 0.6, h * 0.32, w * 0.4, h * 0.3))
      ..style = PaintingStyle.fill;
    final redPath = Path()
      ..moveTo(w, h * 0.34)
      ..cubicTo(w * 0.88, h * 0.46, w * 0.76, h * 0.56, w * 0.65, h * 0.60)
      ..cubicTo(w * 0.78, h * 0.55, w * 0.90, h * 0.47, w, h * 0.42)
      ..close();
    canvas.drawPath(redPath, redPaint);

    // 5. Deep Navy Base Wave (Bottom foundation)
    final navyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.navyBase, AppColors.navyDeepest],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, h * 0.46, w, h * 0.54))
      ..style = PaintingStyle.fill;
    final navyPath = Path()
      ..moveTo(0, h * 0.50)
      ..cubicTo(w * 0.24, h * 0.60, w * 0.52, h * 0.70, w, h * 0.46)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(navyPath, navyPaint);
  }

  void _paintCitySkyline(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final buildingPaint1 = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.skylineTint.withValues(alpha: 0.5),
          AppColors.skylineFade.withValues(alpha: 0.1),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h * 0.5));

    final buildingPaint2 = Paint()
      ..shader = LinearGradient(
        colors: [
          AppColors.skylineShade.withValues(alpha: 0.6),
          AppColors.skylineTint.withValues(alpha: 0.15),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h * 0.5));

    // Background silhouettes of corporate skyscrapers
    canvas.drawRect(Rect.fromLTWH(w * 0.10, h * 0.05, w * 0.14, h * 0.45), buildingPaint1);
    canvas.drawRect(Rect.fromLTWH(w * 0.26, h * 0.14, w * 0.16, h * 0.36), buildingPaint2);
    canvas.drawRect(Rect.fromLTWH(w * 0.44, h * 0.02, w * 0.18, h * 0.48), buildingPaint1);
    canvas.drawRect(Rect.fromLTWH(w * 0.64, h * 0.10, w * 0.15, h * 0.40), buildingPaint2);
    canvas.drawRect(Rect.fromLTWH(w * 0.81, h * 0.06, w * 0.16, h * 0.44), buildingPaint1);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
