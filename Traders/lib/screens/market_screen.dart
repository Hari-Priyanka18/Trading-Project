import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/api_config.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../services/api_client.dart';
import '../services/mobile_market_api_service.dart';
import 'company_details_screen.dart';
import 'group_companies_screen.dart';
import 'top_gainers_losers_screen.dart';
import 'trade_history_screen.dart';

/// Screen 3.1: Market Overview (Figma Reference: 03 — Internal Market / 3.1 Market Overview)
enum MarketPerformanceMode { candlestick, line, bar }

class MarketScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;
  final ScrollController? scrollController;
  final Listenable? chartResetListenable;

  const MarketScreen({
    super.key,
    this.onSwitchTab,
    this.scrollController,
    this.chartResetListenable,
  });

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  String _selectedPerformanceTimeframe = '1D';
  MarketPerformanceMode _performanceChartMode = MarketPerformanceMode.candlestick;
  MobileMarketOverviewData? _overviewData;
  bool _isLoading = true;
  String? _errorMessage;
  List<MarketRecentActivityItem> _recentActivitiesList = [];
  bool _isLoadingRecentActivities = true;
  final Map<String, Map<String, List<double>>> _fetchedPerformanceSeriesByTf = {};
  final Map<String, List<String>> _fetchedPerformanceLabelsByTf = {};
  bool _isLoadingPerformanceChart = false;
  int _performanceFetchToken = 0;
  List<Stock>? _fetchedGainers;
  List<Stock>? _fetchedDecliners;

  @override
  void initState() {
    super.initState();
    widget.chartResetListenable?.addListener(_handleChartReset);
    _fetchMarketOverview();
  }

  @override
  void didUpdateWidget(covariant MarketScreen oldWidget) {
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
    if (_performanceChartMode != MarketPerformanceMode.candlestick) {
      setState(() {
        _performanceChartMode = MarketPerformanceMode.candlestick;
      });
    }
  }

  Future<void> _fetchMarketOverview() async {
    await Future.wait([
      _fetchOverviewOnly(),
      _fetchRecentActivities(),
      _fetchMoversFromBackend(),
    ]);
  }

  Future<void> _fetchMoversFromBackend() async {
    try {
      final results = await Future.wait([
        MobileMarketApiService.instance.getCompanies(filter: 'Gainers'),
        MobileMarketApiService.instance.getCompanies(filter: 'Decliners'),
      ]);
      if (!mounted) return;
      setState(() {
        if (results[0].isSuccess && results[0].data != null) {
          _fetchedGainers = results[0].data!;
        }
        if (results[1].isSuccess && results[1].data != null) {
          _fetchedDecliners = results[1].data!;
        }
      });
    } catch (_) {}
  }

  Future<void> _fetchOverviewOnly() async {
    try {
      final response = await MobileMarketApiService.instance.getMarketOverview();
      if (!mounted) return;
      if (response.isSuccess && response.data != null) {
        _fetchedPerformanceSeriesByTf.clear();
        _fetchedPerformanceLabelsByTf.clear();
        setState(() {
          _overviewData = response.data;
          _isLoading = false;
          _errorMessage = null;
        });
        _fetchPerformanceForTimeframe(_selectedPerformanceTimeframe, forceRefresh: true);
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = response.message;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _fetchRecentActivities() async {
    const avatarColors = [
      Color(0xFF0F172A),
      Color(0xFF2563EB),
      Color(0xFF3B82F6),
      Color(0xFF10B981),
      Color(0xFF334155),
      Color(0xFF1E293B),
    ];

    try {
      final response = await ApiClient.instance.get<List<MarketRecentActivityItem>>(
        ApiConfig.mobileMarketRecentTrades(limit: 6),
        requiresAuth: true,
        fromJson: (json) {
          final List<dynamic> rawList;
          if (json is List) {
            rawList = json;
          } else if (json is Map<String, dynamic>) {
            rawList = (json['trades'] ??
                json['recentTrades'] ??
                json['activities'] ??
                json['recentActivities'] ??
                json['items'] ??
                const []) as List<dynamic>;
          } else {
            rawList = const [];
          }

          final items = <MarketRecentActivityItem>[];
          for (int i = 0; i < rawList.length; i++) {
            final t = rawList[i];
            if (t is! Map<String, dynamic>) continue;

            final companyName = (t['companyName'] ??
                    t['company'] ??
                    t['symbol'] ??
                    t['stockSymbol'] ??
                    t['name'] ??
                    '')
                .toString()
                .trim();
            final shares = (t['quantity'] is num)
                ? (t['quantity'] as num).toInt()
                : ((t['shares'] is num) ? (t['shares'] as num).toInt() : 0);
            final price = (t['tradePrice'] is num)
                ? (t['tradePrice'] as num).toDouble()
                : ((t['price'] is num) ? (t['price'] as num).toDouble() : 0.0);
            final rawTime = (t['timeAgo'] ??
                    t['tradeTime'] ??
                    t['executedAt'] ??
                    t['createdAt'] ??
                    t['time'] ??
                    '')
                .toString()
                .trim();

            String formattedTime = rawTime;
            final parsed = DateTime.tryParse(rawTime);
            if (parsed != null) {
              final diff = DateTime.now().difference(parsed.toLocal());
              if (diff.inSeconds < 60) {
                formattedTime = 'Just now';
              } else if (diff.inMinutes < 60) {
                formattedTime = '${diff.inMinutes} mins ago';
              } else if (diff.inHours < 24) {
                formattedTime = '${diff.inHours} hrs ago';
              } else {
                formattedTime = '${diff.inDays}d ago';
              }
            }

            final displayName = companyName.isNotEmpty ? companyName : 'Company';
            items.add(
              MarketRecentActivityItem(
                companyName: displayName,
                shares: shares,
                price: price,
                timeAgo: formattedTime,
                avatarColor: avatarColors[i % avatarColors.length],
                avatarLetter: displayName[0].toUpperCase(),
              ),
            );
          }
          return items;
        },
      );

      if (!mounted) return;
      setState(() {
        if (response.success && response.data != null) {
          _recentActivitiesList = response.data!;
        } else {
          _recentActivitiesList = [];
        }
        _isLoadingRecentActivities = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _recentActivitiesList = [];
        _isLoadingRecentActivities = false;
      });
    }
  }

  Widget _buildPerformanceChartModeBtn({
    required IconData icon,
    required MarketPerformanceMode mode,
    required String tooltip,
  }) {
    final isSelected = _performanceChartMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _performanceChartMode = mode),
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
            size: 15,
            color: isSelected ? AppColors.primaryBlue : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  void _openStockDetails(Stock stock) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CompanyDetailsScreen(stock: stock),
      ),
    );
  }

  void _showGainersLosersList({required bool isGainer}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TopGainersLosersScreen(
          isGainer: isGainer,
          overviewData: _overviewData,
        ),
      ),
    );
  }

  void _openGroupCompanies() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const GroupCompaniesScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isRealGainer(Stock s) => s.changePercent > 0 || s.change > 0;
    bool isRealLoser(Stock s) => s.changePercent < 0 || s.change < 0;

    final stocks = (_overviewData != null && _overviewData!.companies.isNotEmpty)
        ? _overviewData!.companies
        : const <Stock>[];
    final gainerCandidates = (_fetchedGainers ?? stocks)
        .where(isRealGainer)
        .toList()
      ..sort((a, b) => b.changePercent.compareTo(a.changePercent));
    final loserCandidates = (_fetchedDecliners ?? stocks)
        .where(isRealLoser)
        .toList()
      ..sort((a, b) => a.changePercent.compareTo(b.changePercent));

    final overviewGainer = _overviewData?.topGainer;
    final validOverviewGainer =
        (overviewGainer != null && isRealGainer(overviewGainer)) ? overviewGainer : null;
    final overviewDecliner = _overviewData?.topDecliner;
    final validOverviewDecliner =
        (overviewDecliner != null && isRealLoser(overviewDecliner)) ? overviewDecliner : null;

    final topGainerStock = _fetchedGainers != null
        ? (gainerCandidates.isNotEmpty ? gainerCandidates.first : validOverviewGainer)
        : (validOverviewGainer ?? (gainerCandidates.isNotEmpty ? gainerCandidates.first : null));
    final topDeclinerStock = _fetchedDecliners != null
        ? (loserCandidates.isNotEmpty ? loserCandidates.first : null)
        : (validOverviewDecliner ?? (loserCandidates.isNotEmpty ? loserCandidates.first : null));

    final content = RefreshIndicator(
      onRefresh: _fetchMarketOverview,
      color: AppColors.primaryBlue,
      child: SingleChildScrollView(
        controller: widget.scrollController,
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isLoading && _overviewData == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: LinearProgressIndicator(color: AppColors.primaryBlue, minHeight: 2.5),
              ),
            if (_errorMessage != null && _overviewData == null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.redLightSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.redSoftBorder),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(fontSize: 12, color: AppColors.stockRed),
                ),
              ),

            // Market Performance Graph (from Internal Market Overview)
            _buildMarketPerformanceCard(),
            const SizedBox(height: 16),

            // 1. Top 3 KPI Grid (Figma 3.1)
            Row(
              children: [
                _buildKpiCard(
                  'Total Market Cap',
                  _overviewData?.formattedTotalMarketCap ?? '—',
                  AppColors.navyText,
                ),
                const SizedBox(width: 10),
                _buildKpiCard(
                  "Today's Volume",
                  _overviewData?.formattedTodayVolume ?? '—',
                  AppColors.navyText,
                ),
                const SizedBox(width: 10),
                _buildKpiCard(
                  'Market Sentiment',
                  _overviewData?.marketSentiment ?? '—',
                  AppColors.stockGreen,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 2. Movers Row (Top Gainer & Top Loser - Figma 3.1)
            if (_overviewData != null || topGainerStock != null || topDeclinerStock != null) ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _showGainersLosersList(isGainer: true),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.greenLightTint,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.greenSoftBorder, width: 1.2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Top Gainer',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.stockGreen,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      topGainerStock?.symbol ?? 'No gainers',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: topGainerStock != null ? 14 : 12.5,
                                        fontWeight: topGainerStock != null ? FontWeight.w800 : FontWeight.w600,
                                        color: topGainerStock != null ? AppColors.navyText : AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  if (topGainerStock != null) ...[
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '${topGainerStock.changePercent >= 0 ? '+' : ''}${topGainerStock.changePercent.toStringAsFixed(2)}%',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.stockGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () => _showGainersLosersList(isGainer: false),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.redLightSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.redSoftBorder, width: 1.2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Top Loser',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.stockRed,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      topDeclinerStock?.symbol ?? 'No losers',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: topDeclinerStock != null ? 14 : 12.5,
                                        fontWeight: topDeclinerStock != null ? FontWeight.w800 : FontWeight.w600,
                                        color: topDeclinerStock != null ? AppColors.navyText : AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  if (topDeclinerStock != null) ...[
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '${topDeclinerStock.changePercent >= 0 ? '+' : ''}${topDeclinerStock.changePercent.toStringAsFixed(2)}%',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.stockRed,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Market Activity Card (from Internal Market Overview)
            _buildMarketActivityCard(),
            const SizedBox(height: 16),

            // Recent Activity Card (from Internal Market Overview)
            _buildRecentActivityCard(),
            const SizedBox(height: 20),

            // 3. Section Header: Group Companies (Figma 3.1)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Text(
                    'Group Companies',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                InkWell(
                  onTap: _openGroupCompanies,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      children: const [
                        Icon(Icons.tune_rounded, size: 14, color: AppColors.primaryBlue),
                        SizedBox(width: 4),
                        Text(
                          'Filter',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 4. Compact Group Companies List (Figma 3.1)
            if (_isLoading && stocks.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Loading group companies...',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              )
            else if (stocks.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                alignment: Alignment.center,
                child: const Text(
                  'No group companies found',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
              )
            else
              ...stocks.map((stock) => _buildCompactCompanyCard(stock)),
          ],
        ),
      ),
    );

    if (widget.onSwitchTab != null) {
      return content;
    }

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
          'Internal Market',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: content,
    );
  }

  Widget _buildKpiCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 4),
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
      ),
    );
  }

  Widget _buildCompactCompanyCard(Stock stock, {VoidCallback? onTapOverride}) {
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
          onTap: onTapOverride ?? () => _openStockDetails(stock),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Symbol badge (w-10 h-10 in Figma 3.1)
                Container(
                  width: 40,
                  height: 40,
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

                // Name & Meta (Figma 3.1)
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
                        'Vol: ${stock.volume.toString()} · Cap: ₹${stock.marketCapCr.toStringAsFixed(0)} Cr',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Price & Change % (Figma 3.1)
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
                          fontSize: 10,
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

  String _formatCandleLabel(DateTime t, String timeframe) {
    final local = t.toLocal();
    if (timeframe == '1D') {
      return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    }
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    if (timeframe == '1Y' || timeframe == 'All') {
      final yy = (local.year % 100).toString().padLeft(2, '0');
      return "${months[local.month - 1]} '$yy";
    }
    return '${months[local.month - 1]} ${local.day}';
  }

  /// Fetches historical price series for the top overview companies for [timeframe].
  Future<void> _fetchPerformanceForTimeframe(
    String timeframe, {
    bool forceRefresh = false,
  }) async {
    final companies = _overviewData?.companies.take(5).toList() ?? const <Stock>[];
    if (companies.isEmpty) return;
    if (!forceRefresh && _fetchedPerformanceSeriesByTf.containsKey(timeframe)) return;

    final int requestToken = ++_performanceFetchToken;
    if (mounted) {
      setState(() => _isLoadingPerformanceChart = true);
    }

    try {
      final interval = timeframe == 'All' ? 'ALL' : timeframe;
      final responses = await Future.wait(
        companies.map((s) {
          final id = s.symbol.trim().isNotEmpty ? s.symbol.trim() : s.shortCode.trim();
          return MobileMarketApiService.instance.getPriceHistory(id, interval: interval);
        }),
      );

      if (!mounted) return;

      final seriesMap = <String, List<double>>{};
      List<PriceCandle> longestTimestamped = const [];

      for (int i = 0; i < companies.length; i++) {
        final resp = responses[i];
        if (!resp.success || resp.data == null || resp.data!.isEmpty) continue;

        final validCandles = resp.data!
            .where((c) => (c.close.isFinite && c.close > 0) || (c.open.isFinite && c.open > 0))
            .toList();
        if (validCandles.isEmpty) continue;

        if (validCandles.every((c) => c.time != null)) {
          validCandles.sort((a, b) => a.time!.compareTo(b.time!));
        }

        final pts = validCandles
            .map((c) => (c.close.isFinite && c.close > 0) ? c.close : c.open)
            .toList();
        if (pts.isNotEmpty) {
          seriesMap[companies[i].name] = pts;
        }

        final timed = validCandles.where((c) => c.time != null).toList();
        if (timed.length > longestTimestamped.length) {
          longestTimestamped = timed;
        }
      }

      final labels = longestTimestamped
          .map((c) => _formatCandleLabel(c.time!, timeframe))
          .toList();

      setState(() {
        if (seriesMap.isNotEmpty) {
          _fetchedPerformanceSeriesByTf[timeframe] = seriesMap;
          if (labels.isNotEmpty) {
            _fetchedPerformanceLabelsByTf[timeframe] = labels;
          }
        }
        if (requestToken == _performanceFetchToken) {
          _isLoadingPerformanceChart = false;
        }
      });
    } catch (_) {
      if (!mounted) return;
      if (requestToken == _performanceFetchToken) {
        setState(() => _isLoadingPerformanceChart = false);
      }
    }
  }

  // ===========================================================================
  // COMPANY PERFORMANCE GRAPH (From Internal Market Overview Dashboard)
  // ===========================================================================
  List<String> get _performanceXLabels {
    final fetched = _fetchedPerformanceLabelsByTf[_selectedPerformanceTimeframe];
    if (fetched != null && fetched.isNotEmpty) {
      return fetched;
    }
    if (_selectedPerformanceTimeframe == '1D' &&
        _overviewData != null &&
        _overviewData!.performanceXLabels.isNotEmpty) {
      return _overviewData!.performanceXLabels;
    }
    switch (_selectedPerformanceTimeframe) {
      case '1D':
        return ['09:00', '10:00', '11:00', '12:00', '01:00', '02:00', '03:00', '04:00'];
      case '1W':
        return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
      case '1M':
        return ['Sep 1', 'Sep 8', 'Sep 15', 'Sep 22', 'Sep 28'];
      case '3M':
        return ['Jul', 'Aug', 'Sep', 'Oct'];
      case '1Y':
        return ['Q1', 'Q2', 'Q3', 'Q4'];
      case 'All':
      default:
        return ['2022', '2023', '2024', '2025', '2026'];
    }
  }

  Map<String, List<double>> get _performanceSeries {
    final fetched = _fetchedPerformanceSeriesByTf[_selectedPerformanceTimeframe];
    if (fetched != null && fetched.isNotEmpty) {
      return fetched;
    }
    if (_selectedPerformanceTimeframe == '1D' &&
        _overviewData != null &&
        _overviewData!.performanceSeries.isNotEmpty) {
      return _overviewData!.performanceSeries;
    }
    if (_overviewData != null && _overviewData!.companies.isNotEmpty) {
      final map = <String, List<double>>{};
      for (final s in _overviewData!.companies.take(5)) {
        List<double> pts;
        switch (_selectedPerformanceTimeframe) {
          case '1D':
            pts = s.pricePoints1D;
            break;
          case '1W':
            pts = s.pricePoints1W;
            break;
          case '1M':
          case '3M':
            pts = s.pricePoints1M;
            break;
          case '1Y':
          case 'All':
          default:
            pts = s.pricePoints1Y;
            break;
        }
        if (pts.isEmpty && s.price > 0) {
          pts = [s.price];
        }
        if (pts.isNotEmpty) {
          map[s.name] = pts;
        }
      }
      if (map.isNotEmpty) return map;
    }
    return const {};
  }

  Widget _buildMarketPerformanceCard() {
    final xLabels = _performanceXLabels;
    final series = _performanceSeries;
    final palette = const [
      Color(0xFF2563EB),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFF8B5CF6),
      Color(0xFFEF4444),
      Color(0xFF06B6D4),
    ];
    final colors = <String, Color>{};
    int cIdx = 0;
    series.forEach((key, _) {
      colors[key] = palette[cIdx % palette.length];
      cIdx++;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Heading Out of the Box
        const Text(
          'Market Performance',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 10),

        // Chart Card Box
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timeframe Selector Tabs (Full width, responsive Expanded items)
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: ['1D', '1W', '1M', '3M', '1Y', 'All'].map((tf) {
                    final isSelected = _selectedPerformanceTimeframe == tf;
                    return Expanded(
                      child: InkWell(
                        onTap: () {
                          setState(() => _selectedPerformanceTimeframe = tf);
                          _fetchPerformanceForTimeframe(tf);
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 2,
                                      offset: const Offset(0, 1),
                                    ),
                                  ]
                                : null,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              tf,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                color: isSelected ? AppColors.primaryBlue : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),

              // 3 Variations Mode Switcher: Candlestick, Line, Bar Graph
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildPerformanceChartModeBtn(
                          icon: Icons.candlestick_chart_rounded,
                          mode: MarketPerformanceMode.candlestick,
                          tooltip: 'Candlestick',
                        ),
                        _buildPerformanceChartModeBtn(
                          icon: Icons.show_chart_rounded,
                          mode: MarketPerformanceMode.line,
                          tooltip: 'Line',
                        ),
                        _buildPerformanceChartModeBtn(
                          icon: Icons.bar_chart_rounded,
                          mode: MarketPerformanceMode.bar,
                          tooltip: 'Bar Graph',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Multi-series Bézier chart / Candlestick / Bar Graph
              SizedBox(
                height: 160,
                width: double.infinity,
                child: ClipRect(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (series.isEmpty)
                        Center(
                          child: Text(
                            (_isLoading || _isLoadingPerformanceChart)
                                ? 'Loading market performance...'
                                : 'No market performance data available',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      else
                        CustomPaint(
                          painter: _CompanyPerformanceChartPainter(
                            xLabels: xLabels,
                            series: series,
                            colors: colors,
                            mode: _performanceChartMode,
                          ),
                        ),
                      if (_isLoadingPerformanceChart)
                        const Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: LinearProgressIndicator(
                            color: AppColors.primaryBlue,
                            backgroundColor: Colors.transparent,
                            minHeight: 2,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // MARKET ACTIVITY CARD (From Internal Market Overview Dashboard)
  // ===========================================================================
  Widget _buildMarketActivityCard() {
    final data = _overviewData;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Market Activity',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 14),
          if (_isLoading && data == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Loading market activity...',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          else if (data == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No market activity data yet.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                ),
              ),
            )
          else ...[
            _buildMarketActivityRow(
              icon: Icons.shopping_cart_outlined,
              iconBg: const Color(0xFFE8F5E9),
              iconColor: const Color(0xFF16A34A),
              title: 'Buy Orders',
              value: '${data.buyOrdersCount}',
              changeText: data.buyOrdersChangeText,
            ),
            const Divider(height: 20, thickness: 0.8, color: Color(0xFFF1F5F9)),
            _buildMarketActivityRow(
              icon: Icons.storefront_outlined,
              iconBg: const Color(0xFFFFEBEE),
              iconColor: const Color(0xFFDC2626),
              title: 'Sell Orders',
              value: '${data.sellOrdersCount}',
              changeText: data.sellOrdersChangeText,
            ),
            const Divider(height: 20, thickness: 0.8, color: Color(0xFFF1F5F9)),
            _buildMarketActivityRow(
              icon: Icons.swap_horiz_rounded,
              iconBg: const Color(0xFFF3E8FF),
              iconColor: const Color(0xFF7C3AED),
              title: 'Trades Executed',
              value: '${data.tradesExecutedCount}',
              changeText: data.tradesChangeText,
            ),
            const Divider(height: 20, thickness: 0.8, color: Color(0xFFF1F5F9)),
            _buildMarketActivityRow(
              icon: Icons.storage_rounded,
              iconBg: const Color(0xFFE0F2FE),
              iconColor: const Color(0xFF0284C7),
              title: 'Total Volume (Shares)',
              value: data.formattedTodayVolume,
              changeText: data.volumeChangeText,
            ),
            const Divider(height: 20, thickness: 0.8, color: Color(0xFFF1F5F9)),
            _buildMarketActivityRow(
              icon: Icons.currency_rupee_rounded,
              iconBg: const Color(0xFFFFF7ED),
              iconColor: const Color(0xFFEA580C),
              title: 'Total Turnover (₹)',
              value: data.formattedTotalTurnover,
              changeText: data.turnoverChangeText,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMarketActivityRow({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String value,
    required String changeText,
  }) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 17, color: iconColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.navyText,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          changeText,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF16A34A),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // RECENT ACTIVITY CARD (From Internal Market Overview Dashboard)
  // ===========================================================================
  Widget _buildRecentActivityCard() {
    final activities = _recentActivities;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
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
              const Expanded(
                child: Text(
                  'Recent Activity',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navyText,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const TradeHistoryScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'View All',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(Icons.arrow_forward_rounded, size: 13, color: AppColors.primaryBlue),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_isLoadingRecentActivities && activities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Loading recent activity...',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          else if (activities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No recent activity yet.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...activities.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              final isLast = idx == activities.length - 1;

              return Column(
                children: [
                  _buildRecentActivityItemRow(item),
                  if (!isLast)
                    const Divider(height: 18, thickness: 0.8, color: Color(0xFFF1F5F9)),
                ],
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRecentActivityItemRow(MarketRecentActivityItem item) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: item.avatarColor,
          ),
          alignment: Alignment.center,
          child: Text(
            item.avatarLetter,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.companyName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${item.shares} shares traded at ₹${item.price.toStringAsFixed(2)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          item.timeAgo,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  List<MarketRecentActivityItem> get _recentActivities => _recentActivitiesList;
}

class MarketRecentActivityItem {
  final String companyName;
  final int shares;
  final double price;
  final String timeAgo;
  final Color avatarColor;
  final String avatarLetter;

  const MarketRecentActivityItem({
    required this.companyName,
    required this.shares,
    required this.price,
    required this.timeAgo,
    required this.avatarColor,
    required this.avatarLetter,
  });
}

class _CompanyPerformanceChartPainter extends CustomPainter {
  final List<String> xLabels;
  final Map<String, List<double>> series;
  final Map<String, Color> colors;
  final MarketPerformanceMode mode;

  _CompanyPerformanceChartPainter({
    required this.xLabels,
    required this.series,
    required this.colors,
    required this.mode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double topPadding = 12.0;
    const double bottomGutter = 24.0;
    const double horizontalInset = 8.0;
    final double plotWidth = size.width - (horizontalInset * 2);
    final double chartHeight = size.height - bottomGutter - topPadding;

    if (size.width <= 0 || plotWidth <= 0 || chartHeight <= 0) return;

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    // Build dynamic values across all fetched points (without truncating to xLabels length)
    int maxSeriesLen = 0;
    for (final pts in series.values) {
      if (pts.length > maxSeriesLen) {
        maxSeriesLen = pts.length;
      }
    }
    final int count = maxSeriesLen > 0
        ? maxSeriesLen
        : (xLabels.isNotEmpty ? xLabels.length : 7);
    final List<double> dynamicValues = [];

    if (series.isNotEmpty) {
      for (int i = 0; i < count; i++) {
        double sum = 0.0;
        int n = 0;
        for (final pts in series.values) {
          final validPts = pts.where((p) => p.isFinite && p > 0).toList();
          if (validPts.isNotEmpty) {
            final idx = count > 1
                ? ((i * (validPts.length - 1)) / (count - 1)).round().clamp(0, validPts.length - 1)
                : 0;
            final firstVal = validPts.first;
            final indexedVal = (validPts[idx] / firstVal) * 100.0;
            if (indexedVal.isFinite) {
              sum += indexedVal;
              n++;
            }
          }
        }
        if (n > 0) {
          dynamicValues.add(sum / n);
        }
      }
    }

    if (dynamicValues.isEmpty) {
      canvas.restore();
      return;
    }

    final bool isOverallProfit = dynamicValues.length > 1
        ? dynamicValues.last >= dynamicValues.first
        : true;
    final Color performanceColor =
        isOverallProfit ? AppColors.stockGreen : AppColors.stockRed;

    final double minVal = dynamicValues.reduce(math.min);
    final double maxVal = dynamicValues.reduce(math.max);
    final double padding = (maxVal - minVal > 0)
        ? (maxVal - minVal) * 0.15
        : (maxVal.abs() > 0 ? maxVal.abs() * 0.05 : 1.0);
    final double chartMin = minVal - padding;
    final double chartMax = maxVal + padding;
    final double range = (chartMax - chartMin > 0) ? (chartMax - chartMin) : 1.0;
    final double step = plotWidth / dynamicValues.length;
    final double bottomY = topPadding + chartHeight;

    double getY(double val) {
      final raw = topPadding + chartHeight - (((val - chartMin) / range) * chartHeight);
      return raw.clamp(topPadding, bottomY);
    }

    double getX(int i) => horizontalInset + (i + 0.5) * step;

    // Subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 1.0;
    for (int i = 1; i <= 3; i++) {
      final y = topPadding + (chartHeight * (i / 4));
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (mode == MarketPerformanceMode.line) {
      final points = List.generate(dynamicValues.length, (i) {
        return Offset(getX(i), getY(dynamicValues[i]));
      });

      if (points.length > 1) {
        final path = Path();
        final fillPath = Path();

        path.moveTo(points.first.dx, points.first.dy);
        fillPath.moveTo(points.first.dx, bottomY);
        fillPath.lineTo(points.first.dx, points.first.dy);

        for (int i = 0; i < points.length - 1; i++) {
          final p0 = points[i];
          final p1 = points[i + 1];
          final controlX = (p0.dx + p1.dx) / 2;
          path.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
          fillPath.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
        }

        fillPath.lineTo(points.last.dx, bottomY);
        fillPath.close();

        // Gradient Fill
        final fillPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              performanceColor.withValues(alpha: 0.22),
              performanceColor.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, topPadding, size.width, chartHeight))
          ..style = PaintingStyle.fill;
        canvas.drawPath(fillPath, fillPaint);

        // Stroke Line
        final linePaint = Paint()
          ..color = performanceColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(path, linePaint);
      }

      // Point dots (skip intermediate dots when series is dense so they never crowd)
      final dotPaint = Paint()..color = performanceColor;
      final whiteDotPaint = Paint()..color = Colors.white;
      final bool drawAllDots = points.length <= 20 && step >= 10.0;
      for (int i = 0; i < points.length; i++) {
        if (i == points.length - 1) {
          canvas.drawCircle(points[i], 5.0, dotPaint);
          canvas.drawCircle(points[i], 2.5, whiteDotPaint);
        } else if (drawAllDots) {
          canvas.drawCircle(points[i], 2.5, dotPaint);
        }
      }
    } else if (mode == MarketPerformanceMode.candlestick) {
      final double maxCandleWidth = math.max(1.5, step * 0.72);
      final double candleWidth = (step * 0.45).clamp(1.5, math.min(18.0, maxCandleWidth));

      for (int i = 0; i < dynamicValues.length; i++) {
        final double base = dynamicValues[i];
        final double prev = i > 0
            ? dynamicValues[i - 1]
            : (isOverallProfit ? base * 0.99 : base * 1.01);
        final double open = prev;
        final double close = base;
        final double delta = (chartMax - chartMin) * 0.04;
        final double high = math.max(open, close) + delta;
        final double low = math.min(open, close) - delta;

        final bool isGreen = close >= open;
        final Color candleColor = isGreen ? AppColors.stockGreen : AppColors.stockRed;

        final double x = getX(i);
        final double yOpen = getY(open);
        final double yClose = getY(close);
        final double yHigh = getY(high);
        final double yLow = getY(low);

        // Wick
        final wickPaint = Paint()
          ..color = candleColor
          ..strokeWidth = math.min(1.5, candleWidth)
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(x, yHigh), Offset(x, yLow), wickPaint);

        // Body clamped within [topPadding, bottomY]
        double bodyTop = math.min(yOpen, yClose);
        double bodyBottom = math.max(yOpen, yClose);
        if (bodyBottom - bodyTop < 3.0) {
          final mid = (bodyTop + bodyBottom) / 2;
          bodyTop = (mid - 1.5).clamp(topPadding, math.max(topPadding, bottomY - 3.0));
          bodyBottom = math.min(bottomY, bodyTop + 3.0);
        }
        final double bodyHeight = math.max(bodyBottom - bodyTop, 1.0);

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
    } else if (mode == MarketPerformanceMode.bar) {
      final double maxBarWidth = math.max(1.5, step * 0.75);
      final double barWidth = (step * 0.50).clamp(1.5, math.min(22.0, maxBarWidth));

      for (int i = 0; i < dynamicValues.length; i++) {
        final double x = getX(i);
        final double y = getY(dynamicValues[i]);
        final double barHeight = math.max(bottomY - y, 4.0);
        final double barTop = math.max(topPadding, bottomY - barHeight);
        final double actualHeight = bottomY - barTop;

        final barRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(x - barWidth / 2, barTop, barWidth, actualHeight),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        );

        final bool isBarProfit = i > 0
            ? dynamicValues[i] >= dynamicValues[i - 1]
            : isOverallProfit;
        final Color barColor =
            isBarProfit ? AppColors.stockGreen : AppColors.stockRed;

        final barPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              barColor,
              barColor.withValues(alpha: 0.65),
            ],
          ).createShader(Rect.fromLTWH(x - barWidth / 2, barTop, barWidth, actualHeight));

        canvas.drawRRect(barRect, barPaint);
      }
    }

    // Draw evenly spaced non-overlapping X-axis labels
    if (xLabels.isNotEmpty) {
      final int totalLabels = xLabels.length;
      final int maxLabels = math.max(2, (plotWidth / 56).floor()).clamp(2, 6);
      final List<int> indicesToDraw;
      if (totalLabels <= maxLabels) {
        indicesToDraw = List.generate(totalLabels, (i) => i);
      } else {
        final set = <int>{};
        for (int k = 0; k < maxLabels; k++) {
          final idx = ((k * (totalLabels - 1)) / (maxLabels - 1)).round().clamp(0, totalLabels - 1);
          set.add(idx);
        }
        indicesToDraw = set.toList()..sort();
      }

      double lastRightEdge = -double.infinity;
      for (final i in indicesToDraw) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: xLabels[i],
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: size.width);

        final double centerX = totalLabels == 1
            ? size.width / 2
            : horizontalInset + (i * (plotWidth / totalLabels)) + (plotWidth / totalLabels) / 2;
        final double rawX = centerX - (textPainter.width / 2);
        final double clampedX = rawX.clamp(0.0, math.max(0.0, size.width - textPainter.width));

        if (clampedX < lastRightEdge + 6.0) continue;

        textPainter.paint(
          canvas,
          Offset(clampedX, bottomY + 6),
        );
        lastRightEdge = clampedX + textPainter.width;
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CompanyPerformanceChartPainter oldDelegate) {
    return oldDelegate.xLabels != xLabels ||
        oldDelegate.series != series ||
        oldDelegate.colors != colors ||
        oldDelegate.mode != mode;
  }
}
