import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/mobile_portfolio_models.dart';
import '../services/mobile_portfolio_api_service.dart';

enum PortfolioChartMode { candlestick, line, bar }

class PortfolioOverviewScreen extends StatefulWidget {
  const PortfolioOverviewScreen({super.key});

  @override
  State<PortfolioOverviewScreen> createState() => _PortfolioOverviewScreenState();
}

class _PortfolioOverviewScreenState extends State<PortfolioOverviewScreen> {
  PortfolioChartMode _selectedChartMode = PortfolioChartMode.candlestick;
  MobilePortfolioData? _portfolioData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPortfolioData();
  }

  Future<void> _loadPortfolioData() async {
    try {
      final resp = await MobilePortfolioApiService.instance.getMobilePortfolio();
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _portfolioData = resp.data;
          _errorMessage = null;
          _isLoading = false;
        });
      } else {
        setState(() {
          _portfolioData ??= MobilePortfolioData.empty();
          final msg = resp.message?.trim() ?? '';
          _errorMessage = msg.isNotEmpty ? msg : 'Unable to fetch portfolio data.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _portfolioData ??= MobilePortfolioData.empty();
          _errorMessage = 'Failed to load portfolio data.';
          _isLoading = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> _buildAllocations(MobilePortfolioData data) {
    if (data.allocations.isNotEmpty) {
      return data.allocations.map((a) => a.toLegacyMap()).toList();
    }
    if (data.holdings.isEmpty) {
      return const [];
    }
    final total = data.holdings.fold<double>(0.0, (sum, h) => sum + h.currentValue);
    if (total <= 0) {
      return const [];
    }
    const palette = [
      AppColors.primaryBlue,
      AppColors.stockPurple,
      AppColors.emeraldGreen,
      AppColors.stockAmber,
      AppColors.stockOrange,
      AppColors.stockRed,
    ];
    return List.generate(data.holdings.length, (i) {
      final h = data.holdings[i];
      return {
        'label': h.symbol,
        'name': h.name,
        'company': h.name,
        'pct': (h.currentValue / total) * 100.0,
        'value': (h.currentValue / total) * 100.0,
        'color': palette[i % palette.length],
      };
    });
  }

  ({List<double> values, List<String> labels}) _buildPerformanceSeries(MobilePortfolioData data) {
    if (data.performanceValues.isNotEmpty) {
      final labels = data.performanceLabels.length == data.performanceValues.length
          ? data.performanceLabels
          : List.generate(data.performanceValues.length, (i) => 'P${i + 1}');
      return (values: data.performanceValues, labels: labels);
    }

    // Aggregate real holding chartData points returned by backend if available
    final holdingsWithSeries = data.holdings.where((h) => h.chartData.length >= 2).toList();
    if (holdingsWithSeries.isNotEmpty) {
      final minLen = holdingsWithSeries.map((h) => h.chartData.length).reduce(math.min);
      if (minLen >= 2) {
        final series = List<double>.generate(minLen, (idx) {
          double sum = 0.0;
          for (final h in data.holdings) {
            if (h.chartData.length >= minLen) {
              sum += h.chartData[idx] * h.shares;
            } else {
              sum += h.currentValue;
            }
          }
          return sum;
        });
        if (data.totalPortfolioValue > 0 && series.isNotEmpty) {
          series[series.length - 1] = data.totalPortfolioValue;
        }
        final labels = List<String>.generate(series.length, (i) {
          if (i == 0) return 'Start';
          if (i == series.length - 1) return 'Current';
          return 'T${i + 1}';
        });
        return (values: series, labels: labels);
      }
    }

    // Otherwise plot strictly real backend Invested vs Current Portfolio Value
    if (data.investedCapital > 0 || data.totalPortfolioValue > 0) {
      return (
        values: [data.investedCapital, data.totalPortfolioValue],
        labels: const ['Invested', 'Current'],
      );
    }

    return (values: const [], labels: const []);
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic allocation data from mobile portfolio API
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.navyText),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Portfolio Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
            ),
          ),
        ),
        body: const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue)),
      );
    }

    final data = _portfolioData ?? MobilePortfolioData.empty();
    final allocations = _buildAllocations(data);
    final int holdingsCount = data.holdingsCount ??
        (data.holdings.isNotEmpty ? data.holdings.length : allocations.length);
    final perf = _buildPerformanceSeries(data);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navyText),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Portfolio Overview',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primaryBlue,
        onRefresh: _loadPortfolioData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            if (_errorMessage != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.redLightSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.stockRed.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.stockRed, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(fontSize: 12, color: AppColors.stockRed, fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() => _isLoading = true);
                        _loadPortfolioData();
                      },
                      child: const Text('Retry', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ],
            // 1. Total Portfolio Value Hero Card (Figma 2.2)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Portfolio Value',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data.formattedTotalPortfolioValue,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navyText,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: data.totalGainLossPositive
                          ? AppColors.greenLightTint
                          : AppColors.redLightSurface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          data.totalGainLossPositive
                              ? Icons.arrow_drop_up
                              : Icons.arrow_drop_down,
                          size: 18,
                          color: data.totalGainLossPositive
                              ? AppColors.stockGreen
                              : AppColors.stockRed,
                        ),
                        Text(
                          '${data.formattedTotalGainLossPct} (${data.formattedUnrealizedPL}) Overall',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: data.totalGainLossPositive
                                ? AppColors.stockGreen
                                : AppColors.stockRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.divider),
                  const SizedBox(height: 14),

                  // 3-Column Split: Invested, Unrealized, Realized
                  Row(
                    children: [
                      _buildMetricColumn('Invested', data.formattedInvestedCapital, AppColors.navyText),
                      _buildMetricColumn('Unrealized', data.formattedUnrealizedPL, data.unrealizedPLPositive ? AppColors.stockGreen : AppColors.stockRed),
                      _buildMetricColumn('Realized', data.formattedRealizedPL, data.realizedPLPositive ? AppColors.stockGreen : AppColors.stockRed),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Portfolio Overview Donut Chart Card (Figma 2.2)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Portfolio Overview',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      // Donut Chart Graphic
                      SizedBox(
                        width: 110,
                        height: 110,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(110, 110),
                              painter: _DonutChartPainter(allocations: allocations),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$holdingsCount',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.navyText,
                                  ),
                                ),
                                Text(
                                  holdingsCount == 1 ? 'holding' : 'holdings',
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),

                      // Legend items
                      Expanded(
                        child: allocations.isEmpty
                            ? const Text(
                                'No company allocations yet.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              )
                            : Column(
                                children: allocations.map((item) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            color: item['color'] as Color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '${item['label']} (${item['company']})',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.navyText,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${(item['value'] as double).toStringAsFixed(1)}%',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.navyText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Portfolio Performance Chart Card (Figma 2.2)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Portfolio Performance',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyText,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.all(2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildChartModeBtn(
                              icon: Icons.candlestick_chart_rounded,
                              mode: PortfolioChartMode.candlestick,
                              tooltip: 'Candlestick',
                            ),
                            _buildChartModeBtn(
                              icon: Icons.show_chart_rounded,
                              mode: PortfolioChartMode.line,
                              tooltip: 'Lines',
                            ),
                            _buildChartModeBtn(
                              icon: Icons.bar_chart_rounded,
                              mode: PortfolioChartMode.bar,
                              tooltip: 'Bar Graph',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  if (perf.values.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Center(
                        child: Text(
                          'No portfolio performance data available yet.',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ),
                    )
                  else ...[
                    // Dynamic Performance Chart (Candlestick, Line, or Bar Graph)
                    SizedBox(
                      height: 100,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _PortfolioPerformanceChartPainter(
                          mode: _selectedChartMode,
                          values: perf.values,
                          isPositive: data.totalGainLossPositive,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Dynamic X-axis labels
                    Row(
                      children: perf.labels
                          .map(
                            (lbl) => Expanded(
                              child: Center(
                                child: Text(
                                  lbl,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: AppColors.divider),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Return', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(
                            data.formattedTotalGainLossPct,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: data.totalGainLossPositive ? AppColors.stockGreen : AppColors.stockRed,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Total Gain', style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(
                            data.formattedUnrealizedPL,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: data.unrealizedPLPositive ? AppColors.stockGreen : AppColors.stockRed,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Asset Class Breakdown
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Asset Class Breakdown',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (data.allocations.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Center(
                        child: Text(
                          'No asset allocations found.',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ),
                    )
                  else
                    ...data.allocations.map((a) {
                      return _buildAssetRow(a.name, a.formattedValue, '${a.pct.toStringAsFixed(1)}%');
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildChartModeBtn({
    required IconData icon,
    required PortfolioChartMode mode,
    required String tooltip,
  }) {
    final isSelected = _selectedChartMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _selectedChartMode = mode),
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
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            size: 17,
            color: isSelected ? AppColors.primaryBlue : AppColors.textSubdued,
          ),
        ),
      ),
    );
  }

  Widget _buildMetricColumn(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssetRow(String label, String amount, String pct) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.navyText, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            amount,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.navyText),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.metricCardBgBlue,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              pct,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
            ),
          ),
        ],
      ),
    );
  }
}

// Donut Chart Painter
class _DonutChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> allocations;

  _DonutChartPainter({required this.allocations});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    double startAngle = -math.pi / 2;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18.0
      ..strokeCap = StrokeCap.butt;

    if (allocations.isEmpty) {
      paint.color = AppColors.divider;
      canvas.drawCircle(center, radius - 9, paint);
      return;
    }

    for (final item in allocations) {
      final sweepAngle = (item['value'] as double) / 100 * 2 * math.pi;
      paint.color = item['color'] as Color;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 9),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    if (oldDelegate.allocations.length != allocations.length) return true;
    for (int i = 0; i < allocations.length; i++) {
      if (oldDelegate.allocations[i]['value'] != allocations[i]['value'] ||
          oldDelegate.allocations[i]['color'] != allocations[i]['color']) {
        return true;
      }
    }
    return false;
  }
}

// Portfolio Performance Chart Painter (supporting Line, Candlestick, Bar Graph)
class _PortfolioPerformanceChartPainter extends CustomPainter {
  final PortfolioChartMode mode;
  final List<double> values;
  final bool isPositive;

  _PortfolioPerformanceChartPainter({
    required this.mode,
    required this.values,
    this.isPositive = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) {
      final basePaint = Paint()
        ..color = AppColors.borderSubtle
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      final y = size.height - 10.0;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), basePaint);
      return;
    }

    final int count = values.length;
    final double step = size.width / count;
    final double rawMin = values.reduce(math.min);
    final double rawMax = values.reduce(math.max);
    final double pad = (rawMax - rawMin) > 0 ? (rawMax - rawMin) * 0.15 : (rawMax.abs() * 0.1 + 1.0);
    final double minVal = rawMin - pad;
    final double maxVal = rawMax + pad;
    final double range = (maxVal - minVal > 0) ? (maxVal - minVal) : 1.0;
    final double usableHeight = size.height - 16;
    const double topPadding = 6.0;

    double getY(double val) {
      return topPadding + usableHeight - ((val - minVal) / range * usableHeight);
    }

    if (mode == PortfolioChartMode.line) {
      final points = List.generate(count, (i) {
        final x = (i + 0.5) * step;
        final y = getY(values[i]);
        return Offset(x, y);
      });

      if (points.length == 1) {
        final dotPaint = Paint()..color = AppColors.primaryBlue;
        canvas.drawCircle(points.first, 5.0, dotPaint);
        return;
      }

      // Smooth path
      final path = Path();
      final fillPath = Path();

      path.moveTo(points.first.dx, points.first.dy);
      fillPath.moveTo(points.first.dx, size.height);
      fillPath.lineTo(points.first.dx, points.first.dy);

      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final controlX = (p0.dx + p1.dx) / 2;
        path.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
        fillPath.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
      }

      fillPath.lineTo(points.last.dx, size.height);
      fillPath.close();

      // Gradient Fill
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryBlue.withValues(alpha: 0.22),
            AppColors.primaryBlue.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;
      canvas.drawPath(fillPath, fillPaint);

      // Stroke Line
      final linePaint = Paint()
        ..color = AppColors.primaryBlue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, linePaint);

      // Point dots
      final dotPaint = Paint()..color = AppColors.primaryBlue;
      final whiteDotPaint = Paint()..color = Colors.white;
      for (int i = 0; i < points.length; i++) {
        if (i == points.length - 1) {
          canvas.drawCircle(points[i], 5.0, dotPaint);
          canvas.drawCircle(points[i], 2.5, whiteDotPaint);
        } else {
          canvas.drawCircle(points[i], 2.5, dotPaint);
        }
      }
    } else if (mode == PortfolioChartMode.candlestick) {
      final double candleWidth = (step * 0.45).clamp(8.0, 22.0);

      for (int i = 0; i < count; i++) {
        final double close = values[i];
        final double open = i == 0 ? values[0] : values[i - 1];
        final double high = math.max(open, close);
        final double low = math.min(open, close);

        final bool isGreen = i == 0 ? isPositive : (close >= open);
        final Color candleColor = isGreen ? AppColors.stockGreen : AppColors.stockRed;

        final double x = (i + 0.5) * step;
        final double yOpen = getY(open);
        final double yClose = getY(close);
        final double yHigh = getY(high);
        final double yLow = getY(low);

        // Wick
        final wickPaint = Paint()
          ..color = candleColor
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(x, yHigh), Offset(x, yLow), wickPaint);

        // Body
        final double bodyTop = math.min(yOpen, yClose);
        final double bodyBottom = math.max(yOpen, yClose);
        final double bodyHeight = math.max(bodyBottom - bodyTop, 4.0);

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
    } else if (mode == PortfolioChartMode.bar) {
      final double barWidth = (step * 0.50).clamp(10.0, 26.0);

      for (int i = 0; i < count; i++) {
        final double x = (i + 0.5) * step;
        final double y = getY(values[i]);
        final double barHeight = math.max(size.height - y, 4.0);

        final barRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(x - barWidth / 2, y, barWidth, barHeight),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        );

        final barPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryBlue,
              AppColors.primaryBlue.withValues(alpha: 0.65),
            ],
          ).createShader(Rect.fromLTWH(x - barWidth / 2, y, barWidth, barHeight));

        canvas.drawRRect(barRect, barPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PortfolioPerformanceChartPainter oldDelegate) {
    return oldDelegate.mode != mode ||
        oldDelegate.isPositive != isPositive ||
        !listEquals(oldDelegate.values, values);
  }
}
