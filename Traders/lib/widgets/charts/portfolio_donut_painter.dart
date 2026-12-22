import 'dart:math' as math;
import 'package:flutter/material.dart';

class PortfolioDonutPainter extends CustomPainter {
  final List<double> percentages; // e.g. [84.7, 13.7, 8.1, 3.9]
  final List<Color> colors;

  PortfolioDonutPainter({
    required this.percentages,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double strokeWidth = 18.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final double total = percentages.fold(0.0, (sum, val) => sum + val);
    if (total == 0) return;

    double startAngle = -math.pi / 2;

    for (int i = 0; i < percentages.length; i++) {
      final sweepAngle = (percentages[i] / total) * 2 * math.pi;

      final paint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle - 0.04, // slight gap between slices
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant PortfolioDonutPainter oldDelegate) {
    return oldDelegate.percentages != percentages || oldDelegate.colors != colors;
  }
}
