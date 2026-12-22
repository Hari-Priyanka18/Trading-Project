import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../models/mobile_portfolio_models.dart';
import '../services/mobile_portfolio_api_service.dart';
import 'company_details_screen.dart';

/// Screen 7.2: Holdings (Figma Reference: 07 — Portfolio / 7.2 Holdings)
/// Dedicated holdings screen showing group company holdings with 5-column stats,
/// lock pills, currency metrics, and mini sparkline trend charts.
class MyHoldingsScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;
  final String? filterSymbol;

  const MyHoldingsScreen({
    super.key,
    this.onSwitchTab,
    this.filterSymbol,
  });

  @override
  State<MyHoldingsScreen> createState() => _MyHoldingsScreenState();
}

class _MyHoldingsScreenState extends State<MyHoldingsScreen> {
  MobilePortfolioData? _portfolioData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final resp = await MobilePortfolioApiService.instance.getMobilePortfolio();
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _portfolioData = resp.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _portfolioData ??= MobilePortfolioData.empty();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _portfolioData ??= MobilePortfolioData.empty();
          _isLoading = false;
        });
      }
    }
  }

  static String _formatIndianCurrency(num value) {
    final isNeg = value < 0;
    final absVal = value.abs().round();
    final s = absVal.toString();
    if (s.length <= 3) return (isNeg ? '-' : '') + s;

    final lastThree = s.substring(s.length - 3);
    final remaining = s.substring(0, s.length - 3);

    final StringBuffer buf = StringBuffer();
    for (int i = 0; i < remaining.length; i++) {
      if (i > 0 && (remaining.length - i) % 2 == 0) {
        buf.write(',');
      }
      buf.write(remaining[i]);
    }
    buf.write(',');
    buf.write(lastThree);

    return (isNeg ? '-' : '') + buf.toString();
  }

  static String _formatNumberWithDecimals(double value) {
    final parts = value.toStringAsFixed(2).split('.');
    final wholeFormatted = _formatIndianCurrency(int.parse(parts[0]));
    return '$wholeFormatted.${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'Holdings',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }

    final realHoldings = _portfolioData?.holdings.map((h) => h.toLegacyMap()).toList() ?? [];
    final displayList = widget.filterSymbol != null
        ? realHoldings
            .where((h) =>
                (h['code'] as String).toUpperCase() == widget.filterSymbol!.toUpperCase() ||
                (h['symbol'] as String).toUpperCase() == widget.filterSymbol!.toUpperCase())
            .toList()
        : realHoldings;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Holdings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.navyText,
              ),
            ),
            if (widget.filterSymbol != null)
              Text(
                'Showing ${widget.filterSymbol} only',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue,
                ),
              ),
          ],
        ),
      ),
      body: displayList.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.pie_chart_outline_rounded,
                        color: AppColors.primaryBlue,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No Active Holdings',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'No active shareholdings yet. Buy shares on the Internal Market to track performance.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: RefreshIndicator(
                  color: AppColors.primaryBlue,
                  onRefresh: _loadData,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    itemCount: displayList.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
              final h = displayList[index];
              final stock = h['stock'] as Stock;
              final locked = h['locked'] as int;
              final pl = h['pl'] as double;
              final plPct = h['plPct'] as double;
              final isPositive = pl >= 0;
              final plSign = isPositive ? '+' : '';
              final chartPoints = h['chartData'] as List<double>;

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.025),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CompanyDetailsScreen(stock: stock),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Top Header Row (Figma 7.2)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Left: Code + Lock Pill + Company Name
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          h['code'] as String,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primaryBlue,
                                          ),
                                        ),
                                        if (locked > 0) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0x1AF59E0B), // amber-500/10
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: const Color(0x33F59E0B)),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Text(
                                                  '🔒 ',
                                                  style: TextStyle(fontSize: 9),
                                                ),
                                                Text(
                                                  '$locked',
                                                  style: const TextStyle(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFFD97706),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      h['name'] as String,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Right: Formatted Currency Value & P&L Trend
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '₹${_formatIndianCurrency(h['currentValue'] as num)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.navyText,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$plSign${plPct.toStringAsFixed(2)}% ($plSign₹${_formatIndianCurrency(pl)})',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isPositive ? AppColors.stockGreen : AppColors.stockRed,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),
                          const Divider(height: 1, color: AppColors.divider),
                          const SizedBox(height: 12),

                          // 2. Middle 5-Column Stats Row: QTY, AVG, LTP, AVAIL., OWN% (Figma 7.2)
                          Row(
                            children: [
                              _buildStatCol('QTY', _formatIndianCurrency(h['shares'] as num)),
                              _buildStatCol('AVG', '₹${_formatIndianCurrency(h['avgPrice'] as num)}'),
                              _buildStatCol('LTP', '₹${_formatNumberWithDecimals(h['currentPrice'] as double)}'),
                              _buildStatCol('AVAIL.', _formatIndianCurrency(h['available'] as num)),
                              _buildStatCol('OWN%', '${(h['ownershipPct'] as double).toStringAsFixed(3)}%'),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // 3. Bottom Sparkline Trend Chart (Figma 7.2 `ae`)
                          SparklineMiniChart(
                            data: chartPoints,
                            color: isPositive ? AppColors.stockGreen : AppColors.stockRed,
                            height: 28,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

  Widget _buildStatCol(String label, String value) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.navyText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Alias for Figma 7.2 nomenclature
typedef HoldingsScreen = MyHoldingsScreen;

/// Figma 7.2 Sparkline Mini Chart with gradient fill underneath
class SparklineMiniChart extends StatelessWidget {
  final List<double> data;
  final Color color;
  final double height;

  const SparklineMiniChart({
    super.key,
    required this.data,
    required this.color,
    this.height = 28,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(data: data, color: color),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;

  _SparklinePainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final minVal = data.reduce((a, b) => a < b ? a : b);
    final maxVal = data.reduce((a, b) => a > b ? a : b);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final linePath = Path();
    final fillPath = Path();

    final stepX = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      // Invert Y so highest value is at top
      final normY = (data[i] - minVal) / range;
      final y = size.height - (normY * (size.height - 4)) - 2;

      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    // Fill area gradient
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.22),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Line stroke
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => true;
}
