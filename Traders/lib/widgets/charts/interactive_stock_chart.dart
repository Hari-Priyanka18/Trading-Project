import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

enum ChartMode { candlestick, line, bar }

class InteractiveStockChart extends StatefulWidget {
  final List<double> dataPoints;
  final bool isPositive;
  final double currentPrice;
  final double change;
  final double changePercent;
  final ChartMode initialMode;
  final ValueChanged<String>? onTimeframeChanged;
  final Listenable? chartResetListenable;

  const InteractiveStockChart({
    super.key,
    required this.dataPoints,
    required this.isPositive,
    required this.currentPrice,
    required this.change,
    required this.changePercent,
    this.initialMode = ChartMode.candlestick,
    this.onTimeframeChanged,
    this.chartResetListenable,
  });

  @override
  State<InteractiveStockChart> createState() => _InteractiveStockChartState();
}

class _InteractiveStockChartState extends State<InteractiveStockChart> {
  int _selectedTimeframeIndex = 0;
  final List<String> _timeframes = ['1D', '1W', '1M', '1Y'];
  late ChartMode _chartMode;
  int? _hoveredIndex;

  @override
  void initState() {
    super.initState();
    _chartMode = widget.initialMode;
    widget.chartResetListenable?.addListener(_handleChartReset);
  }

  @override
  void didUpdateWidget(covariant InteractiveStockChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chartResetListenable != widget.chartResetListenable) {
      oldWidget.chartResetListenable?.removeListener(_handleChartReset);
      widget.chartResetListenable?.addListener(_handleChartReset);
    }
  }

  @override
  void dispose() {
    widget.chartResetListenable?.removeListener(_handleChartReset);
    super.dispose();
  }

  void _handleChartReset() {
    if (!mounted) return;
    if (_chartMode != widget.initialMode) {
      setState(() {
        _chartMode = widget.initialMode;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.dataPoints.isEmpty
        ? [100.0, 102.0]
        : (widget.dataPoints.length == 1
            ? [widget.dataPoints.first * 0.995, widget.dataPoints.first]
            : widget.dataPoints);
    final displayPrice = _hoveredIndex != null && _hoveredIndex! < points.length
        ? points[_hoveredIndex!]
        : widget.currentPrice;

    final themeColor = widget.isPositive ? AppColors.stockGreen : AppColors.stockRed;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Live Price and Mode Switcher
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '₹${displayPrice.toStringAsFixed(2)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyText,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          widget.isPositive
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 14,
                          color: themeColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${widget.isPositive ? '+' : ''}${widget.change.toStringAsFixed(2)} (${widget.isPositive ? '+' : ''}${widget.changePercent.toStringAsFixed(2)}%)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: themeColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.grayLightBg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _hoveredIndex != null ? 'Inspect' : 'Live',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Candlestick vs Line vs Bar Graph Toggle
              Container(
                decoration: BoxDecoration(
                  color: AppColors.neutralLightBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildModeIcon(
                      icon: Icons.candlestick_chart_rounded,
                      mode: ChartMode.candlestick,
                      tooltip: 'Candlestick',
                    ),
                    _buildModeIcon(
                      icon: Icons.show_chart_rounded,
                      mode: ChartMode.line,
                      tooltip: 'Line',
                    ),
                    _buildModeIcon(
                      icon: Icons.bar_chart_rounded,
                      mode: ChartMode.bar,
                      tooltip: 'Bar Graph',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Interactive Chart Canvas
          SizedBox(
            height: 180,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final canvasWidth = constraints.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (details) {
                    _updateHoverIndex(details.localPosition.dx, canvasWidth, points.length);
                  },
                  onTapDown: (details) {
                    _updateHoverIndex(details.localPosition.dx, canvasWidth, points.length);
                  },
                  onTapUp: (_) => setState(() => _hoveredIndex = null),
                  onHorizontalDragEnd: (_) => setState(() => _hoveredIndex = null),
                  child: CustomPaint(
                    size: Size(canvasWidth, 180),
                    painter: _chartMode == ChartMode.candlestick
                        ? _StockCandleChartPainter(
                            data: points,
                            isPositive: widget.isPositive,
                            hoveredIndex: _hoveredIndex,
                          )
                        : (_chartMode == ChartMode.line
                            ? _StockLineChartPainter(
                                data: points,
                                isPositive: widget.isPositive,
                                hoveredIndex: _hoveredIndex,
                              )
                            : _StockBarChartPainter(
                                data: points,
                                isPositive: widget.isPositive,
                                hoveredIndex: _hoveredIndex,
                              )),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Timeframe Selectors (1D, 1W, 1M, 1Y)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_timeframes.length, (index) {
              final isSelected = index == _selectedTimeframeIndex;
              final label = _timeframes[index];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0.0 : 4.0,
                    right: index == _timeframes.length - 1 ? 0.0 : 4.0,
                  ),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedTimeframeIndex = index;
                        _hoveredIndex = null;
                      });
                      widget.onTimeframeChanged?.call(label);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryBlue
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _updateHoverIndex(double localX, double totalWidth, int count) {
    if (count <= 1 || totalWidth <= 0) return;
    final int idx;
    if (_chartMode == ChartMode.line) {
      const double hPad = 6.0;
      final usableWidth = math.max(1.0, totalWidth - hPad * 2);
      final double step = usableWidth / (count - 1);
      idx = ((localX - hPad) / step).round().clamp(0, count - 1);
    } else {
      final double step = totalWidth / count;
      idx = (localX / step).floor().clamp(0, count - 1);
    }
    if (idx != _hoveredIndex) {
      setState(() => _hoveredIndex = idx);
    }
  }

  Widget _buildModeIcon({
    required IconData icon,
    required ChartMode mode,
    required String tooltip,
  }) {
    final isSelected = _chartMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _chartMode = mode),
      child: Tooltip(
        message: tooltip,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            size: 18,
            color: isSelected ? AppColors.primaryBlue : AppColors.textSubdued,
          ),
        ),
      ),
    );
  }
}

class _StockLineChartPainter extends CustomPainter {
  final List<double> data;
  final bool isPositive;
  final int? hoveredIndex;

  _StockLineChartPainter({
    required this.data,
    required this.isPositive,
    this.hoveredIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty || size.width <= 0 || size.height <= 0) return;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final double minVal = data.reduce(math.min);
    final double maxVal = data.reduce(math.max);
    final double range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);
    const double topPadding = 8.0;
    const double bottomPadding = 12.0;
    const double hPad = 6.0;
    final double usableHeight = size.height - topPadding - bottomPadding;
    final double usableWidth = math.max(1.0, size.width - hPad * 2);

    // Draw horizontal grid lines
    final gridPaint = Paint()
      ..color = AppColors.graySoftBg
      ..strokeWidth = 1.0;
    for (int i = 0; i <= 3; i++) {
      final double y = topPadding + usableHeight * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final double stepX = data.length > 1 ? usableWidth / (data.length - 1) : 0.0;
    final path = Path();
    final fillPath = Path();

    final List<Offset> points = [];
    for (int i = 0; i < data.length; i++) {
      final double x = hPad + i * stepX;
      final double normalized = (data[i] - minVal) / range;
      final double y = topPadding + usableHeight - (normalized * usableHeight * 0.86 + usableHeight * 0.07);
      points.add(Offset(x, y));
    }

    path.moveTo(points.first.dx, points.first.dy);
    fillPath.moveTo(points.first.dx, topPadding + usableHeight);
    fillPath.lineTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlX = (p0.dx + p1.dx) / 2;
      path.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
      fillPath.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
    }

    fillPath.lineTo(points.last.dx, topPadding + usableHeight);
    fillPath.close();

    // Gradient fill under curve
    final fillColor = isPositive ? AppColors.stockGreen : AppColors.stockRed;
    final fillGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        fillColor.withValues(alpha: 0.22),
        fillColor.withValues(alpha: 0.0),
      ],
    );

    final fillPaint = Paint()
      ..shader = fillGradient.createShader(Rect.fromLTWH(0, topPadding, size.width, usableHeight))
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    // Stroke line
    final linePaint = Paint()
      ..color = fillColor
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, linePaint);

    // Draw Crosshair & Indicator if Hovered
    if (hoveredIndex != null && hoveredIndex! < points.length) {
      final activePoint = points[hoveredIndex!];

      // Vertical guide line
      final dashedPaint = Paint()
        ..color = AppColors.textSubdued.withValues(alpha: 0.5)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(activePoint.dx, topPadding),
        Offset(activePoint.dx, topPadding + usableHeight),
        dashedPaint,
      );

      // Outer ring
      canvas.drawCircle(
        activePoint,
        6.5,
        Paint()..color = fillColor.withValues(alpha: 0.3),
      );
      // Inner dot
      canvas.drawCircle(
        activePoint,
        3.5,
        Paint()..color = fillColor,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StockLineChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.hoveredIndex != hoveredIndex ||
        oldDelegate.isPositive != isPositive;
  }
}

class _StockCandleChartPainter extends CustomPainter {
  final List<double> data;
  final bool isPositive;
  final int? hoveredIndex;

  _StockCandleChartPainter({
    required this.data,
    required this.isPositive,
    this.hoveredIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const double topPadding = 8.0;
    const double bottomPadding = 12.0;
    final double chartHeight = size.height - bottomPadding - topPadding;
    if (size.width <= 0 || chartHeight <= 0) return;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final double baseMin = data.reduce(math.min);
    final double baseMax = data.reduce(math.max);
    final double baseSpread = (baseMax - baseMin) > 0
        ? (baseMax - baseMin)
        : (baseMax > 0 ? baseMax * 0.02 : 1.0);
    final double wickDelta = baseSpread * 0.12;

    final List<({double open, double close, double high, double low})> candles = [];
    double minVal = double.infinity;
    double maxVal = double.negativeInfinity;

    for (int i = 0; i < data.length; i++) {
      final double close = data[i];
      final double open = i > 0
          ? data[i - 1]
          : (isPositive ? close - baseSpread * 0.18 : close + baseSpread * 0.18);
      final double high = math.max(open, close) + wickDelta;
      final double low = math.min(open, close) - wickDelta;
      candles.add((open: open, close: close, high: high, low: low));
      if (low < minVal) minVal = low;
      if (high > maxVal) maxVal = high;
    }

    final double padding = (maxVal - minVal) * 0.08;
    final double chartMin = minVal - padding;
    final double chartMax = maxVal + padding;
    final double range = (chartMax - chartMin > 0) ? (chartMax - chartMin) : 1.0;
    final double step = size.width / data.length;

    double getY(double val) {
      return topPadding + chartHeight - (((val - chartMin) / range) * chartHeight);
    }

    // Subtle horizontal grid lines matching Market Performance
    final gridPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 1.0;
    for (int i = 0; i <= 3; i++) {
      final y = topPadding + (chartHeight * (i / 3));
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final double candleWidth = (step * 0.45).clamp(8.0, 18.0);

    for (int i = 0; i < candles.length; i++) {
      final c = candles[i];
      final bool isGreen = c.close >= c.open;
      final Color candleColor =
          isGreen ? AppColors.stockGreen : AppColors.stockRed;

      final double x = (i + 0.5) * step;
      final double yOpen = getY(c.open);
      final double yClose = getY(c.close);
      final double yHigh = getY(c.high);
      final double yLow = getY(c.low);

      // Wick
      final wickPaint = Paint()
        ..color = candleColor
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(x, yHigh), Offset(x, yLow), wickPaint);

      // Body
      final double bodyTop = math.min(yOpen, yClose);
      final double bodyBottom = math.max(yOpen, yClose);
      final double bodyHeight = math.max(bodyBottom - bodyTop, 3.0);

      final bodyRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, bodyTop + bodyHeight / 2),
          width: candleWidth,
          height: bodyHeight,
        ),
        const Radius.circular(2.5),
      );

      canvas.drawRRect(bodyRect, Paint()..color = candleColor);
    }

    // Draw Crosshair & Indicator if Hovered
    if (hoveredIndex != null && hoveredIndex! < data.length) {
      final activeX = (hoveredIndex! + 0.5) * step;
      final activeY = getY(data[hoveredIndex!]);

      // Vertical guide line
      final guidePaint = Paint()
        ..color = AppColors.primaryBlue.withValues(alpha: 0.4)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;

      const double dashHeight = 4.0;
      const double dashSpace = 3.0;
      double startY = topPadding;
      while (startY < topPadding + chartHeight) {
        canvas.drawLine(
          Offset(activeX, startY),
          Offset(activeX, math.min(startY + dashHeight, topPadding + chartHeight)),
          guidePaint,
        );
        startY += dashHeight + dashSpace;
      }

      // Outer halo
      canvas.drawCircle(
        Offset(activeX, activeY),
        7.0,
        Paint()
          ..color = AppColors.primaryBlue.withValues(alpha: 0.2)
          ..style = PaintingStyle.fill,
      );

      // Inner dot
      canvas.drawCircle(
        Offset(activeX, activeY),
        3.5,
        Paint()
          ..color = AppColors.primaryBlue
          ..style = PaintingStyle.fill,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StockCandleChartPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.hoveredIndex != hoveredIndex;
  }
}

class _StockBarChartPainter extends CustomPainter {
  final List<double> data;
  final bool isPositive;
  final int? hoveredIndex;

  _StockBarChartPainter({
    required this.data,
    required this.isPositive,
    this.hoveredIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty || size.width <= 0 || size.height <= 0) return;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final double minVal = data.reduce(math.min);
    final double maxVal = data.reduce(math.max);
    final double range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);
    const double topPadding = 8.0;
    const double bottomPadding = 12.0;
    final double usableHeight = size.height - topPadding - bottomPadding;

    // Draw horizontal grid lines
    final gridPaint = Paint()
      ..color = AppColors.graySoftBg
      ..strokeWidth = 1.0;
    for (int i = 0; i <= 3; i++) {
      final double y = topPadding + usableHeight * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final double stepX = size.width / data.length;
    final double barWidth = (stepX * 0.58).clamp(4.0, 18.0);

    for (int i = 0; i < data.length; i++) {
      final double normalized = ((data[i] - minVal) / range).clamp(0.06, 1.0);
      final double barHeight = normalized * usableHeight * 0.88;
      final double x = (i * stepX) + (stepX / 2);
      final double top = topPadding + usableHeight - barHeight;

      final bool isUp = i > 0 ? data[i] >= data[i - 1] : isPositive;
      final Color barColor = isUp ? AppColors.stockGreen : AppColors.stockRed;
      final bool isHovered = hoveredIndex == i;

      final rrect = RRect.fromRectAndCorners(
        Rect.fromLTWH(x - barWidth / 2, top, barWidth, barHeight),
        topLeft: const Radius.circular(3),
        topRight: const Radius.circular(3),
      );

      final paint = Paint()
        ..color = isHovered ? barColor : barColor.withValues(alpha: 0.82)
        ..style = PaintingStyle.fill;

      canvas.drawRRect(rrect, paint);

      if (isHovered) {
        final borderPaint = Paint()
          ..color = barColor
          ..strokeWidth = 1.8
          ..style = PaintingStyle.stroke;
        canvas.drawRRect(rrect, borderPaint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _StockBarChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.hoveredIndex != hoveredIndex ||
        oldDelegate.isPositive != isPositive;
  }
}
