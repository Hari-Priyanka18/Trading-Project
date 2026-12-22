import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../services/mobile_market_api_service.dart';
import 'company_details_screen.dart';
import 'group_companies_screen.dart';

/// Full-screen display for Top Gainers & Top Losers
class TopGainersLosersScreen extends StatefulWidget {
  final bool isGainer;
  final MobileMarketOverviewData? overviewData;

  const TopGainersLosersScreen({
    super.key,
    this.isGainer = true,
    this.overviewData,
  });

  @override
  State<TopGainersLosersScreen> createState() => _TopGainersLosersScreenState();
}

class _TopGainersLosersScreenState extends State<TopGainersLosersScreen> {
  late bool _isGainerSelected;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Stock> _allStocks = [];
  bool _isLoading = false;
  int _fetchToken = 0;

  @override
  void initState() {
    super.initState();
    _isGainerSelected = widget.isGainer;
    _initStocks();
    _fetchLatest();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _initStocks() {
    final rawStocks = widget.overviewData?.companies ?? const <Stock>[];

    final Set<String> seen = {};
    final List<Stock> combined = [];

    void addStock(Stock s) {
      if (seen.add(s.symbol)) {
        combined.add(s);
      }
    }

    if (widget.overviewData?.topGainer != null) {
      addStock(widget.overviewData!.topGainer!);
    }
    if (widget.overviewData?.topDecliner != null) {
      addStock(widget.overviewData!.topDecliner!);
    }
    for (final s in rawStocks) {
      addStock(s);
    }

    setState(() {
      _allStocks = combined;
    });
  }

  Future<void> _fetchLatest() async {
    final token = ++_fetchToken;
    final filter = _isGainerSelected ? 'Gainers' : 'Decliners';
    setState(() => _isLoading = true);
    try {
      final response = await MobileMarketApiService.instance.getCompanies(filter: filter);
      if (!mounted || token != _fetchToken) return;
      if (response.isSuccess && response.data != null) {
        setState(() {
          _allStocks = response.data!;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (!mounted || token != _fetchToken) return;
      setState(() => _isLoading = false);
    }
  }

  List<Stock> get _filteredStocks {
    final filtered = _allStocks.where((s) {
      final matchesGainer = _isGainerSelected
          ? (s.changePercent > 0 || s.change > 0)
          : (s.changePercent < 0 || s.change < 0);
      if (!matchesGainer) return false;

      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return s.symbol.toLowerCase().contains(q) ||
          s.name.toLowerCase().contains(q) ||
          s.sector.toLowerCase().contains(q);
    }).toList();

    filtered.sort((a, b) {
      return _isGainerSelected
          ? b.changePercent.compareTo(a.changePercent)
          : a.changePercent.compareTo(b.changePercent);
    });

    return filtered;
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
    final stocks = _filteredStocks;
    final title = _isGainerSelected ? 'Top Gainers' : 'Top Losers';
    final accentColor = _isGainerSelected ? AppColors.stockGreen : AppColors.stockRed;
    final accentBg = _isGainerSelected ? AppColors.greenLightTint : AppColors.redLightSurface;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navyText),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: accentBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accentColor.withValues(alpha: 0.3)),
              ),
              child: Text(
                '${stocks.length} Companies',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isLoading)
            const LinearProgressIndicator(
              color: AppColors.primaryBlue,
              minHeight: 2.5,
            ),

          // Header Controls (Toggle Tabs & Search Bar)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                // Gainers / Losers Segmented Toggle
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (!_isGainerSelected) {
                              setState(() => _isGainerSelected = true);
                              _initStocks();
                              _fetchLatest();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _isGainerSelected ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: _isGainerSelected
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 1),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.trending_up_rounded,
                                  size: 16,
                                  color: _isGainerSelected
                                      ? AppColors.stockGreen
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Top Gainers',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: _isGainerSelected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: _isGainerSelected
                                        ? AppColors.stockGreen
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            if (_isGainerSelected) {
                              setState(() => _isGainerSelected = false);
                              _initStocks();
                              _fetchLatest();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: !_isGainerSelected ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: !_isGainerSelected
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 1),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.trending_down_rounded,
                                  size: 16,
                                  color: !_isGainerSelected
                                      ? AppColors.stockRed
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Top Losers',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: !_isGainerSelected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: !_isGainerSelected
                                        ? AppColors.stockRed
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Search Bar
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: const TextStyle(fontSize: 13, color: AppColors.navyText),
                    decoration: InputDecoration(
                      hintText: _isGainerSelected
                          ? 'Search top gainers...'
                          : 'Search top losers...',
                      hintStyle: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textSecondary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 16, color: AppColors.textSecondary),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.borderSubtle),

          // Stocks List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchLatest,
              color: AppColors.primaryBlue,
              child: _isLoading && stocks.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primaryBlue),
                    )
                  : stocks.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded, size: 48, color: AppColors.neutralIcon),
                            const SizedBox(height: 10),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No companies found for "$_searchQuery"'
                                  : 'No companies in this category',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      itemCount: stocks.length,
                      itemBuilder: (context, index) {
                        final stock = stocks[index];
                        return _buildStockCard(stock);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockCard(Stock stock) {
    final isGainer = stock.isGainer;
    final changeColor = isGainer ? AppColors.stockGreen : AppColors.stockRed;
    final changeBg = isGainer ? AppColors.greenLightTint : AppColors.redLightSurface;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _openStockDetails(stock),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Symbol badge
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.metricCardBgBlue,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderBlueLight),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    stock.symbol,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Name & Metadata
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stock.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Vol: ${stock.volume} · Cap: ₹${stock.marketCapCr.toStringAsFixed(0)} Cr',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (stock.pricePoints1D.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        CustomPaint(
                          size: const Size(70, 16),
                          painter: MiniSparklinePainter(
                            dataPoints: stock.pricePoints1D,
                            isPositive: isGainer,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Price & Change % badge
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${stock.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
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

