import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../services/mobile_market_api_service.dart';
import 'trade_screen.dart';

/// Screen 3.4: Market Chart (Figma Reference: 03 — Internal Market / 3.4 Market Chart)
enum MarketChartDisplayMode { candlestick, line, bar }

class MarketChartScreen extends StatefulWidget {
  final Stock? initialStock;

  const MarketChartScreen({
    super.key,
    this.initialStock,
  });

  @override
  State<MarketChartScreen> createState() => _MarketChartScreenState();
}

class _MarketChartScreenState extends State<MarketChartScreen> {
  late Stock _currentStock;
  String _selectedTimeframe = '1M';
  int? _scrubbedIndex;
  MarketChartDisplayMode _chartMode = MarketChartDisplayMode.candlestick;
  List<Stock> _allCompanies = [];
  List<PriceCandle> _candles = [];
  bool _isLoadingChart = true;

  final List<String> _timeframes = ['1D', '1W', '1M', '3M', '1Y'];

  @override
  void initState() {
    super.initState();
    _currentStock = widget.initialStock ?? Stock.empty();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _fetchCompanies();
    if (mounted && _currentStock.symbol.isNotEmpty) {
      await _fetchPriceHistory();
    } else if (mounted) {
      setState(() => _isLoadingChart = false);
    }
  }

  Future<void> _fetchCompanies() async {
    final response = await MobileMarketApiService.instance.getCompanies();
    if (!mounted) return;
    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      setState(() {
        _allCompanies = response.data!;
        // Update _currentStock if matched
        final match = _allCompanies.firstWhere(
          (c) => c.symbol == _currentStock.symbol || c.shortCode == _currentStock.shortCode,
          orElse: () => _allCompanies.first,
        );
        _currentStock = match;
      });
    }
  }

  Future<void> _fetchPriceHistory() async {
    if (_currentStock.symbol.trim().isEmpty) {
      if (mounted) setState(() => _isLoadingChart = false);
      return;
    }
    setState(() => _isLoadingChart = true);
    final response = await MobileMarketApiService.instance.getPriceHistory(
      _currentStock.symbol,
      interval: _selectedTimeframe,
    );
    if (!mounted) return;
    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      setState(() {
        _candles = response.data!;
        _isLoadingChart = false;
      });
    } else {
      setState(() {
        _candles = [];
        _isLoadingChart = false;
      });
    }
  }

  List<double> get _chartPoints {
    if (_candles.isNotEmpty) {
      return _candles.map((c) => c.close).toList();
    }
    List<double> pts;
    if (_selectedTimeframe == '1D') {
      pts = _currentStock.pricePoints1D;
    } else if (_selectedTimeframe == '1W') {
      pts = _currentStock.pricePoints1W;
    } else if (_selectedTimeframe == '1M') {
      pts = _currentStock.pricePoints1M;
    } else if (_selectedTimeframe == '3M') {
      pts = _currentStock.pricePoints1M;
    } else {
      pts = _currentStock.pricePoints1Y;
    }
    if (pts.isNotEmpty) return pts;
    return _currentStock.price > 0 ? [_currentStock.price] : const [];
  }

  List<String> get _timelineLabels {
    if (_candles.isNotEmpty) {
      final step = math.max(1, (_candles.length / 5).floor());
      final labels = <String>[];
      for (int i = 0; i < _candles.length; i += step) {
        final t = _candles[i].time;
        if (t != null) {
          if (_selectedTimeframe == '1D') {
            labels.add('${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
          } else {
            const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
            labels.add('${months[t.month - 1]} ${t.day}');
          }
        }
      }
      if (labels.isNotEmpty) return labels;
    }
    switch (_selectedTimeframe) {
      case '1D':
        return ['09:15', '10:45', '12:15', '13:45', '15:30'];
      case '1W':
        return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
      case '1M':
        return ['Sep 1', 'Sep 8', 'Sep 15', 'Sep 22', 'Sep 28'];
      case '3M':
        return ['Jul 1', 'Jul 20', 'Aug 10', 'Aug 30', 'Sep 28'];
      case '1Y':
      default:
        return ["Oct '25", "Jan '26", "Apr '26", "Jul '26", "Oct '26"];
    }
  }

  double get _displayPrice {
    final points = _chartPoints;
    if (_scrubbedIndex != null && _scrubbedIndex! >= 0 && _scrubbedIndex! < points.length) {
      return points[_scrubbedIndex!];
    }
    return _currentStock.price;
  }

  void _openTradeScreen({required bool isBuy}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TradeScreen(
          preselectedStock: _currentStock,
          initialIsBuy: isBuy,
        ),
      ),
    );
  }

  void _showCompanyPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Select Group Company',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navyText,
                    ),
                  ),
                ),
              ),
              const Divider(color: Color(0xFFE2E8F0), height: 1),
              Expanded(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _allCompanies.isNotEmpty ? _allCompanies.length : 1,
                  separatorBuilder: (_, _) => const Divider(color: Color(0xFFF1F5F9), height: 1),
                  itemBuilder: (_, index) {
                    final stock = _allCompanies.isNotEmpty ? _allCompanies[index] : _currentStock;
                    final isSelected = stock.shortCode == _currentStock.shortCode;

                    return ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                      leading: Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Text(
                          stock.shortCode,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? const Color(0xFF2563EB) : AppColors.navyText,
                          ),
                        ),
                      ),
                      title: Text(
                        stock.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navyText,
                        ),
                      ),
                      subtitle: Text(
                        '₹${stock.price.toStringAsFixed(2)} · ${stock.isGainer ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: stock.isGainer ? const Color(0xFF059669) : const Color(0xFFDC2626),
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle_rounded, color: Color(0xFF2563EB), size: 20)
                          : null,
                      onTap: () {
                        setState(() {
                          _currentStock = stock;
                          _scrubbedIndex = null;
                        });
                        _fetchPriceHistory();
                        Navigator.of(ctx).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatVolume(int vol) {
    return vol.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  Widget _buildModeToggle({
    required IconData icon,
    required MarketChartDisplayMode mode,
    required String tooltip,
  }) {
    final isSelected = _chartMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _chartMode = mode),
      child: Tooltip(
        message: tooltip,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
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
            size: 16,
            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stock = _currentStock;
    final isGainer = stock.isGainer;
    final prevClose = stock.price - stock.change;
    final points = _chartPoints;

    return Scaffold(
      backgroundColor: Colors.white, // Clean white background as requested
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navyText),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Text(
          '${stock.shortCode} Chart',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
        actions: [
          // Company Switcher Dropdown Pill
          InkWell(
            onTap: _showCompanyPicker,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stock.shortCode,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: AppColors.navyText,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Price Header (Figma 3.4)
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '₹${_displayPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                    color: AppColors.navyText,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isGainer ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isGainer ? const Color(0xFFA7F3D0) : const Color(0xFFFECACA),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isGainer ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                        size: 11,
                        color: isGainer ? const Color(0xFF059669) : const Color(0xFFDC2626),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${isGainer ? '+' : '-'}₹${stock.change.abs().toStringAsFixed(2)} (${isGainer ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isGainer ? const Color(0xFF059669) : const Color(0xFFDC2626),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2. Chart Card (Figma 3.4 Card `T p="p-4"`)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  if (_isLoadingChart)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: LinearProgressIndicator(color: AppColors.primaryBlue, minHeight: 2),
                    ),

                  // Timeframe Selector Tabs & Chart Mode Switcher
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: _timeframes.map((tf) {
                              final isSelected = tf == _selectedTimeframe;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedTimeframe = tf;
                                      _scrubbedIndex = null;
                                    });
                                    _fetchPriceHistory();
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
                                      borderRadius: BorderRadius.circular(7),
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: const Color(0xFF2563EB).withValues(alpha: 0.25),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    child: Text(
                                      tf,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? Colors.white : const Color(0xFF64748B),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildModeToggle(
                              icon: Icons.candlestick_chart_rounded,
                              mode: MarketChartDisplayMode.candlestick,
                              tooltip: 'Candlestick',
                            ),
                            _buildModeToggle(
                              icon: Icons.show_chart_rounded,
                              mode: MarketChartDisplayMode.line,
                              tooltip: 'Line',
                            ),
                            _buildModeToggle(
                              icon: Icons.bar_chart_rounded,
                              mode: MarketChartDisplayMode.bar,
                              tooltip: 'Bar Graph',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // SVG-like Bézier Interactive Chart
                  GestureDetector(
                    onHorizontalDragDown: (details) {
                      final width = context.size?.width ?? 320;
                      final ratio = (details.localPosition.dx / width).clamp(0.0, 1.0);
                      final index = (ratio * (points.length - 1)).round();
                      setState(() => _scrubbedIndex = index);
                    },
                    onHorizontalDragUpdate: (details) {
                      final width = context.size?.width ?? 320;
                      final ratio = (details.localPosition.dx / width).clamp(0.0, 1.0);
                      final index = (ratio * (points.length - 1)).round();
                      setState(() => _scrubbedIndex = index);
                    },
                    onHorizontalDragEnd: (_) {
                      setState(() => _scrubbedIndex = null);
                    },
                    child: SizedBox(
                      width: double.infinity,
                      height: 140,
                      child: CustomPaint(
                        painter: _MarketChartPainter(
                          dataPoints: points,
                          scrubbedIndex: _scrubbedIndex,
                          chartColor: isGainer ? AppColors.stockGreen : AppColors.stockRed,
                          mode: _chartMode,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Timeline Date Labels
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: _timelineLabels.map((lbl) {
                      return Text(
                        lbl,
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. OHLCV Data Card (Figma 3.4 Card `T p="p-4"`)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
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
                  const Text(
                    'OHLCV Data',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // 2-Column Grid (Row 1: Open & High)
                  _buildOhlcvRow(
                    label1: 'Open',
                    val1: '₹${stock.dayOpen.toStringAsFixed(2)}',
                    label2: 'High',
                    val2: '₹${stock.dayHigh.toStringAsFixed(2)}',
                    val2Color: const Color(0xFF059669),
                  ),
                  // Row 2: Low & Prev. Close
                  _buildOhlcvRow(
                    label1: 'Low',
                    val1: '₹${stock.dayLow.toStringAsFixed(2)}',
                    val1Color: const Color(0xFFDC2626),
                    label2: 'Prev. Close',
                    val2: '₹${prevClose.toStringAsFixed(2)}',
                  ),
                  // Row 3: Volume & Market Cap
                  _buildOhlcvRow(
                    label1: 'Volume',
                    val1: _formatVolume(stock.volume),
                    label2: 'Market Cap',
                    val2: '₹${stock.marketCapCr.toStringAsFixed(0)} Cr',
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: const Color(0xFFE2E8F0)),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Buy Button (Figma 3.4)
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _openTradeScreen(isBuy: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF059669), // bg-emerald-600
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Buy ${stock.shortCode}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Sell Button (Figma 3.4)
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _openTradeScreen(isBuy: false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626), // bg-red-600
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Sell ${stock.shortCode}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOhlcvRow({
    required String label1,
    required String val1,
    Color? val1Color,
    required String label2,
    required String val2,
    Color? val2Color,
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(color: const Color(0xFFF1F5F9)),
              ),
      ),
      child: Row(
        children: [
          // Column 1
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label1,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    val1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                      color: val1Color ?? AppColors.navyText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 16, color: const Color(0xFFE2E8F0)),
          // Column 2
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    label2,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                ),
                Text(
                  val2,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'monospace',
                    color: val2Color ?? AppColors.navyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom Canvas Painter rendering smooth Bézier spline chart matching Figma's SVG path
/// with linear gradient fill and touch scrubber indicator on clean white background.
class _MarketChartPainter extends CustomPainter {
  final List<double> dataPoints;
  final int? scrubbedIndex;
  final Color chartColor;
  final MarketChartDisplayMode mode;

  _MarketChartPainter({
    required this.dataPoints,
    required this.scrubbedIndex,
    required this.chartColor,
    required this.mode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final minVal = dataPoints.reduce(math.min);
    final maxVal = dataPoints.reduce(math.max);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    // Padding inside chart area
    final topPadding = 10.0;
    final bottomPadding = 12.0;
    final chartHeight = size.height - topPadding - bottomPadding;

    final double stepX = dataPoints.length > 1 ? size.width / (dataPoints.length - 1) : size.width;

    // Subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 1.0;
    for (int i = 1; i <= 3; i++) {
      final y = topPadding + (chartHeight * (i / 4));
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Compute pixel points
    final List<Offset> points = [];
    for (int i = 0; i < dataPoints.length; i++) {
      final x = i * stepX;
      final normalized = (dataPoints[i] - minVal) / range;
      final y = size.height - bottomPadding - (normalized * chartHeight);
      points.add(Offset(x, y));
    }

    if (mode == MarketChartDisplayMode.line) {
      // Build smooth cubic Bézier stroke and fill paths
      final strokePath = Path();
      final fillPath = Path();

      strokePath.moveTo(points[0].dx, points[0].dy);
      fillPath.moveTo(points[0].dx, size.height);
      fillPath.lineTo(points[0].dx, points[0].dy);

      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];

        final controlX = (p0.dx + p1.dx) / 2;
        strokePath.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
        fillPath.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
      }

      fillPath.lineTo(points.last.dx, size.height);
      fillPath.close();

      // 1. Draw Linear Gradient Fill underneath curve
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            chartColor.withValues(alpha: 0.18),
            chartColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill;
      canvas.drawPath(fillPath, fillPaint);

      // 2. Draw Stroke Line
      final strokePaint = Paint()
        ..color = chartColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(strokePath, strokePaint);

      // 3. Draw End Marker Dot
      final endPoint = points.last;
      final dotHaloPaint = Paint()
        ..color = chartColor.withValues(alpha: 0.2)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(endPoint, 8, dotHaloPaint);

      final dotPaint = Paint()
        ..color = chartColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(endPoint, 4.5, dotPaint);

      final dotWhiteCenter = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(endPoint, 2, dotWhiteCenter);
    } else if (mode == MarketChartDisplayMode.candlestick) {
      final candleStep = size.width / dataPoints.length;
      final candleWidth = (candleStep * 0.55).clamp(4.0, 14.0);

      for (int i = 0; i < dataPoints.length; i++) {
        final close = dataPoints[i];
        final open = i > 0 ? dataPoints[i - 1] : close * 0.995;
        final isGreen = close >= open;
        final candleColor = isGreen ? AppColors.stockGreen : AppColors.stockRed;

        final high = math.max(open, close) + (range * 0.04);
        final low = math.min(open, close) - (range * 0.04);

        final x = (i * candleStep) + (candleStep / 2);
        final yOpen = size.height - bottomPadding - ((open - minVal) / range * chartHeight);
        final yClose = size.height - bottomPadding - ((close - minVal) / range * chartHeight);
        final yHigh = size.height - bottomPadding - ((high - minVal) / range * chartHeight);
        final yLow = size.height - bottomPadding - ((low - minVal) / range * chartHeight);

        // Wick
        canvas.drawLine(
          Offset(x, yHigh),
          Offset(x, yLow),
          Paint()
            ..color = candleColor
            ..strokeWidth = 1.3,
        );

        // Body
        final top = math.min(yOpen, yClose);
        final bottom = math.max(yOpen, yClose);
        final height = math.max(bottom - top, 2.0);

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, top + height / 2),
              width: candleWidth,
              height: height,
            ),
            const Radius.circular(2),
          ),
          Paint()..color = candleColor,
        );
      }
    } else if (mode == MarketChartDisplayMode.bar) {
      final barStep = size.width / dataPoints.length;
      final barWidth = (barStep * 0.55).clamp(4.0, 16.0);

      for (int i = 0; i < dataPoints.length; i++) {
        final normalized = ((dataPoints[i] - minVal) / range).clamp(0.06, 1.0);
        final barHeight = normalized * chartHeight;
        final x = (i * barStep) + (barStep / 2);
        final top = size.height - bottomPadding - barHeight;

        final isGreen = i > 0 ? dataPoints[i] >= dataPoints[i - 1] : true;
        final barColor = isGreen ? AppColors.stockGreen : AppColors.stockRed;
        final isHovered = scrubbedIndex == i;

        final rrect = RRect.fromRectAndCorners(
          Rect.fromLTWH(x - barWidth / 2, top, barWidth, barHeight),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        );

        final paint = Paint()
          ..color = isHovered ? barColor : barColor.withValues(alpha: 0.82)
          ..style = PaintingStyle.fill;

        canvas.drawRRect(rrect, paint);
      }
    }

    // 4. Scrubbing Cursor & Tooltip Indicator
    if (scrubbedIndex != null &&
        scrubbedIndex! >= 0 &&
        scrubbedIndex! < points.length) {
      final scrubPt = points[scrubbedIndex!];

      // Vertical guideline
      final linePaint = Paint()
        ..color = const Color(0xFF94A3B8)
        ..strokeWidth = 1.0;
      canvas.drawLine(
        Offset(scrubPt.dx, 0),
        Offset(scrubPt.dx, size.height),
        linePaint,
      );

      // Scrubbed Dot
      final scrubGlow = Paint()
        ..color = chartColor.withValues(alpha: 0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(scrubPt, 9, scrubGlow);

      final scrubDot = Paint()
        ..color = chartColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(scrubPt, 5, scrubDot);

      final scrubCenter = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(scrubPt, 2.5, scrubCenter);
    }
  }

  @override
  bool shouldRepaint(covariant _MarketChartPainter oldDelegate) {
    return oldDelegate.scrubbedIndex != scrubbedIndex ||
        oldDelegate.dataPoints != dataPoints ||
        oldDelegate.chartColor != chartColor ||
        oldDelegate.mode != mode;
  }
}
