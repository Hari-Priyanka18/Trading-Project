import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../services/mobile_market_api_service.dart';
import 'company_details_screen.dart';

/// Screen 3.2: Group Companies (Figma Reference: 03 — Internal Market / 3.2 Group Companies)
class GroupCompaniesScreen extends StatefulWidget {
  const GroupCompaniesScreen({super.key});

  @override
  State<GroupCompaniesScreen> createState() => _GroupCompaniesScreenState();
}

class _GroupCompaniesScreenState extends State<GroupCompaniesScreen> {
  String _searchQuery = '';
  int _selectedFilterIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  List<Stock> _stocks = [];
  bool _isLoading = true;
  int _fetchToken = 0;

  final List<String> _filters = [
    'All',
    'Gainers',
    'Decliners',
    'High Volume',
    'Low P/E',
  ];

  @override
  void initState() {
    super.initState();
    _fetchCompanies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCompanies() async {
    final int token = ++_fetchToken;
    final filter = _filters[_selectedFilterIndex];
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    try {
      final response = await MobileMarketApiService.instance.getCompanies(
        filter: filter != 'All' ? filter : null,
        search: _searchQuery.trim().isNotEmpty ? _searchQuery.trim() : null,
      );
      if (!mounted || token != _fetchToken) return;
      if (response.isSuccess && response.data != null) {
        setState(() {
          _stocks = response.data!;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (_) {
      if (!mounted || token != _fetchToken) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Stock> _applyFilterAndSearch(List<Stock> source) {
    final filter = _filters[_selectedFilterIndex];
    final q = _searchQuery.trim().toLowerCase();

    final filtered = source.where((s) {
      if (q.isNotEmpty) {
        final matchesSearch = s.name.toLowerCase().contains(q) ||
            s.symbol.toLowerCase().contains(q) ||
            s.shortCode.toLowerCase().contains(q) ||
            s.sector.toLowerCase().contains(q);
        if (!matchesSearch) return false;
      }

      switch (filter) {
        case 'Gainers':
          return s.changePercent > 0 || s.change > 0;
        case 'Decliners':
          return s.changePercent < 0 || s.change < 0;
        case 'High Volume':
          return s.volume > 20000;
        case 'Low P/E':
          return s.peRatio > 0 && s.peRatio < 20.0;
        case 'All':
        default:
          return true;
      }
    }).toList();

    switch (filter) {
      case 'Gainers':
        filtered.sort((a, b) => b.changePercent.compareTo(a.changePercent));
        break;
      case 'Decliners':
        filtered.sort((a, b) => a.changePercent.compareTo(b.changePercent));
        break;
      case 'High Volume':
        filtered.sort((a, b) => b.volume.compareTo(a.volume));
        break;
      case 'Low P/E':
        filtered.sort((a, b) => a.peRatio.compareTo(b.peRatio));
        break;
    }

    return filtered;
  }

  void _onFilterChanged(int i) {
    setState(() {
      _selectedFilterIndex = i;
    });
    _fetchCompanies();
  }

  void _onSearchChanged(String val) {
    setState(() {
      _searchQuery = val;
    });
    _fetchCompanies();
  }

  void _openStockDetails(Stock stock) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CompanyDetailsScreen(stock: stock),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stocks = _applyFilterAndSearch(_stocks);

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
          'Group Companies',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchCompanies,
        color: AppColors.primaryBlue,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(color: AppColors.primaryBlue, minHeight: 2.5),
                ),

              // 1. Search Bar (Figma 3.2)
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(fontSize: 13.5, color: AppColors.navyText),
                  decoration: InputDecoration(
                    hintText: 'Search companies...',
                    hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 16, color: AppColors.textSecondary),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 2. Filter Pills Row (Figma 3.2)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: List.generate(_filters.length, (i) {
                    final isSelected = _selectedFilterIndex == i;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: GestureDetector(
                        onTap: () => _onFilterChanged(i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7.5),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryBlue : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? AppColors.primaryBlue : AppColors.borderSubtle,
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            _filters[i],
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 16),

              // 3. Detailed Companies List (Figma 3.2)
              if (stocks.isEmpty && !_isLoading)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  alignment: Alignment.center,
                  child: Column(
                    children: const [
                      Icon(Icons.search_off_rounded, size: 48, color: AppColors.neutralIcon),
                      SizedBox(height: 10),
                      Text(
                        'No companies match your search or filter',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...stocks.map((stock) => _buildCompanyCard(stock)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyCard(Stock stock) {
    final isGainer = stock.isGainer;
    final changeColor = isGainer ? AppColors.stockGreen : AppColors.stockRed;
    final changeBg = isGainer ? AppColors.greenLightTint : AppColors.redLightSurface;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openStockDetails(stock),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Symbol badge (w-11 h-11 in Figma 3.2)
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.metricCardBgBlue,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderBlueLight),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    stock.symbol,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Middle: Name, stats & sparkline (Figma 3.2)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stock.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'P/E ${stock.peRatio.toStringAsFixed(1)} · EPS ₹${stock.eps.toStringAsFixed(1)} · Div ${stock.dividendYield.toStringAsFixed(1)}%',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Mini Sparkline Chart (w: 100, h: 24 in Figma 3.2)
                      CustomPaint(
                        size: const Size(100, 24),
                        painter: MiniSparklinePainter(
                          dataPoints: stock.pricePoints1D,
                          isPositive: isGainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Right: Price, Change %, Shares volume (Figma 3.2)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${stock.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: changeBg,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${isGainer ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: changeColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${stock.volume.toString()} shares',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mini Sparkline Painter matching Figma 3.2 SVG sparkline component
class MiniSparklinePainter extends CustomPainter {
  final List<double> dataPoints;
  final bool isPositive;

  const MiniSparklinePainter({
    required this.dataPoints,
    required this.isPositive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (dataPoints.isEmpty) return;

    final color = isPositive ? AppColors.stockGreen : AppColors.stockRed;
    final minVal = dataPoints.reduce((a, b) => a < b ? a : b);
    final maxVal = dataPoints.reduce((a, b) => a > b ? a : b);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final path = Path();
    final stepX = size.width / (dataPoints.length - 1);

    for (int i = 0; i < dataPoints.length; i++) {
      final x = i * stepX;
      final y = size.height - ((dataPoints[i] - minVal) / range * (size.height - 4) + 2);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Gradient fill under the curve
    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.20),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Stroke line
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant MiniSparklinePainter oldDelegate) {
    return oldDelegate.dataPoints != dataPoints || oldDelegate.isPositive != isPositive;
  }
}
