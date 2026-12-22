import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../widgets/app_header_bar.dart';
import '../widgets/app_bottom_nav_bar.dart';

import 'company_details_screen.dart';
import 'my_holdings_screen.dart';
import 'trade_history_screen.dart';
import 'transaction_statement_screen.dart';
import 'ownership_statement_screen.dart';
import 'recent_activities_screen.dart';
import 'pl_report_screen.dart';
import 'return_analysis_screen.dart';
import 'recent_transactions_screen.dart';
import '../models/mobile_dashboard_models.dart';
import '../models/mobile_portfolio_models.dart';
import '../services/mobile_dashboard_api_service.dart';
import '../services/mobile_portfolio_api_service.dart';

enum PortfolioAnalyticsChartMode { candlestick, line, bar }

class PortfolioScreen extends StatefulWidget {
  final int initialTab;
  final ValueChanged<int>? onSwitchTab;
  final ScrollController? scrollController;
  final Listenable? chartResetListenable;

  const PortfolioScreen({
    super.key,
    this.initialTab = 0,
    this.onSwitchTab,
    this.scrollController,
    this.chartResetListenable,
  });

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  // 0: Overview, 1: Holdings, 2: Trade History, 3: Orders, 4: Positions, 5: Analytics, 6: P&L Report, 7: Statements
  late int _selectedTab;
  final ScrollController _scrollController = ScrollController();
  PortfolioAnalyticsChartMode _analyticsChartMode = PortfolioAnalyticsChartMode.candlestick;

  Widget _buildAnalyticsChartModeBtn({
    required IconData icon,
    required PortfolioAnalyticsChartMode mode,
    required String tooltip,
  }) {
    final isSelected = _analyticsChartMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _analyticsChartMode = mode),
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

  final List<String> _tabs = [
    'Overview',
    'Orders',
    'Positions',
    'Analytics',
  ];

  // Orders tab filter
  int _orderFilterIndex = 0;
  final List<String> _orderFilters = ['All', 'Open', 'Completed', 'Cancelled'];

  // P&L tab period filter
  int _plPeriodIndex = 0;
  final List<String> _plPeriods = ['FY 2026-27', 'FY 2025-26', 'This Month', 'This Quarter'];
  int _plSegmentIndex = 0; // 0: All, 1: Profit, 2: Loss
  final List<String> _plSegments = ['All', 'Profit', 'Loss'];

  // Portfolio Data dynamically fetched from dedicated mobile portfolio API
  MobilePortfolioData? _portfolioData;
  List<MobileDashboardTransactionModel> _recentTransactions = const [];
  bool _isLoadingPortfolio = true;

  double get _totalPortfolioValue => _portfolioData?.totalPortfolioValue ?? 0.0;
  double get _investedCapital => _portfolioData?.investedCapital ?? 0.0;
  double get _unrealizedPL => _portfolioData?.unrealizedPL ?? 0.0;
  double get _realizedPL => _portfolioData?.realizedPL ?? 0.0;
  double get _todayChange => _portfolioData?.todayChange ?? 0.0;
  double get _todayChangePct => _portfolioData?.todayChangePct ?? 0.0;

  List<Map<String, dynamic>> get _allocations {
    if (_portfolioData != null && _portfolioData!.allocations.isNotEmpty) {
      return _portfolioData!.allocations.map((a) => a.toLegacyMap()).toList();
    }
    if (_holdings.isNotEmpty) {
      final total = _holdings.fold<double>(0.0, (sum, h) => sum + ((h['currentValue'] as num?)?.toDouble() ?? 0.0));
      final colors = [
        AppColors.primaryBlue,
        AppColors.stockPurple,
        AppColors.emeraldGreen,
        AppColors.stockAmber,
        AppColors.stockOrange,
        AppColors.stockRed,
      ];
      int i = 0;
      return _holdings.map((h) {
        final val = (h['currentValue'] as num?)?.toDouble() ?? 0.0;
        final pct = total > 0 ? (val / total * 100) : (100.0 / _holdings.length);
        final col = colors[i % colors.length];
        i++;
        return {
          'label': (h['symbol'] ?? h['code'] ?? 'ATG').toString(),
          'name': (h['company'] ?? h['name'] ?? 'Company').toString(),
          'pct': double.parse(pct.toStringAsFixed(1)),
          'color': col,
          'value': double.parse(pct.toStringAsFixed(1)),
        };
      }).toList();
    }
    return const [];
  }

  List<Map<String, dynamic>> get _holdings =>
      _portfolioData?.holdings.map((h) => h.toLegacyMap()).toList() ?? [];

  List<Map<String, dynamic>> get _orders {
    if (_portfolioData != null && _portfolioData!.orders.isNotEmpty) {
      return _portfolioData!.orders.map((o) => {
        'id': o.orderNo.isNotEmpty ? o.orderNo : 'ORD-${o.orderId}',
        'type': o.orderSide.toLowerCase(),
        'company': o.symbol,
        'companyName': o.companyName,
        'qty': o.quantity,
        'price': o.price,
        'total': o.orderValue,
        'date': o.placedAt,
        'status': o.status,
      }).toList();
    }
    return const [];
  }

  bool _matchesOrderStatus(String rawStatus, String filter) {
    final s = rawStatus.trim().toLowerCase();
    final f = filter.trim().toLowerCase();

    if (f == 'all') return true;

    if (f == 'open') {
      return s == 'open' ||
          s == 'pending' ||
          s == 'active' ||
          s == 'submitted' ||
          s == 'in_progress' ||
          s == 'in progress' ||
          s == 'queued' ||
          s == 'awaiting match' ||
          s == 'partially_filled' ||
          s.contains('open') ||
          s.contains('pend') ||
          s.contains('escrow') ||
          s.contains('negot');
    }

    if (f == 'completed') {
      return s == 'completed' ||
          s == 'executed' ||
          s == 'filled' ||
          s == 'settled' ||
          s == 'closed' ||
          s == 'success' ||
          s.contains('complet') ||
          s.contains('execut') ||
          s.contains('fill') ||
          s.contains('settl');
    }

    if (f == 'cancelled' || f == 'canceled') {
      return s == 'cancelled' ||
          s == 'canceled' ||
          s == 'rejected' ||
          s == 'expired' ||
          s == 'failed' ||
          s.contains('cancel') ||
          s.contains('reject') ||
          s.contains('expir');
    }

    return s == f;
  }

  List<Map<String, dynamic>> get _investedGainers {
    final list = _holdings.where((h) => (h['plPct'] as num) >= 0).toList();
    list.sort((a, b) => (b['plPct'] as num).compareTo(a['plPct'] as num));
    return list;
  }

  List<Map<String, dynamic>> get _investedLosers {
    final list = _holdings.where((h) => (h['plPct'] as num) < 0).toList();
    list.sort((a, b) => (a['plPct'] as num).compareTo(b['plPct'] as num));
    if (list.isEmpty && _holdings.isNotEmpty) {
      final all = List<Map<String, dynamic>>.from(_holdings)
        ..sort((a, b) => (a['plPct'] as num).compareTo(b['plPct'] as num));
      return all.take(1).toList();
    }
    return list;
  }

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, _tabs.length - 1);
    widget.chartResetListenable?.addListener(_handleChartReset);
    _loadPortfolioData();
  }

  @override
  void didUpdateWidget(covariant PortfolioScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chartResetListenable != widget.chartResetListenable) {
      oldWidget.chartResetListenable?.removeListener(_handleChartReset);
      widget.chartResetListenable?.addListener(_handleChartReset);
    }
  }

  void _handleChartReset() {
    if (!mounted) return;
    if (_analyticsChartMode != PortfolioAnalyticsChartMode.candlestick) {
      setState(() {
        _analyticsChartMode = PortfolioAnalyticsChartMode.candlestick;
      });
    }
  }

  Future<void> _loadPortfolioData() async {
    try {
      final portfolioFuture = MobilePortfolioApiService.instance.getMobilePortfolio();
      final dashboardFuture = MobileDashboardApiService.instance.getMobileDashboard();
      final resp = await portfolioFuture;
      final dashResp = await dashboardFuture;
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _portfolioData = resp.data;
          if (dashResp.success && dashResp.data != null) {
            _recentTransactions = dashResp.data!.recentTransactions;
          }
          _isLoadingPortfolio = false;
        });
      } else {
        setState(() {
          _portfolioData ??= MobilePortfolioData.empty();
          if (dashResp.success && dashResp.data != null) {
            _recentTransactions = dashResp.data!.recentTransactions;
          }
          _isLoadingPortfolio = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _portfolioData ??= MobilePortfolioData.empty();
          _isLoadingPortfolio = false;
        });
      }
    }
  }

  @override
  void dispose() {
    widget.chartResetListenable?.removeListener(_handleChartReset);
    _scrollController.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    setState(() {
      _selectedTab = index.clamp(0, _tabs.length - 1);
      _analyticsChartMode = PortfolioAnalyticsChartMode.candlestick;
    });
  }

  void _openStockDetails(Stock stock) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CompanyDetailsScreen(stock: stock)),
    );
  }

  void _openPortfolioGainersLosers({required bool isGainer}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _PortfolioGainersLosersScreen(
          isGainer: isGainer,
          gainers: _investedGainers,
          losers: _investedLosers,
        ),
      ),
    );
  }

  void _openHoldingsScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MyHoldingsScreen(onSwitchTab: widget.onSwitchTab)),
    );
  }

  void _openTradeHistoryScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TradeHistoryScreen(onSwitchTab: widget.onSwitchTab)),
    );
  }

  void _openRecentTransactions() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RecentTransactionsScreen()),
    );
  }

  void _openOwnershipStatementScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => OwnershipStatementScreen(onSwitchTab: widget.onSwitchTab)),
    );
  }

  void _openTransactionStatementScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => TransactionStatementScreen(onSwitchTab: widget.onSwitchTab)),
    );
  }

  void _openRecentActivitiesScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecentActivitiesScreen(onSwitchTab: widget.onSwitchTab)),
    );
  }

  void _openPlReportScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlReportScreen(onSwitchTab: widget.onSwitchTab)),
    );
  }

  void _openReturnAnalysisScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ReturnAnalysisScreen()),
    );
  }

  void _showStatementsPopup() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          elevation: 10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.metricCardBgBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.receipt_long_rounded,
                              color: AppColors.primaryBlue,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Statements',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navyText,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.slateGray400),
                        tooltip: 'Close',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Select the audited statement you want to view',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildStatementOptionTile(
                    icon: Icons.pie_chart_rounded,
                    iconColor: AppColors.primaryBlue,
                    iconBgColor: AppColors.metricCardBgBlue,
                    title: 'Ownership Statement',
                    subtitle: 'Audited Demat equity holdings & company ownership %',
                    onTap: () {
                      Navigator.pop(ctx);
                      _openOwnershipStatementScreen();
                    },
                  ),
                  const SizedBox(height: 10),
                  _buildStatementOptionTile(
                    icon: Icons.receipt_long_rounded,
                    iconColor: AppColors.stockPurple,
                    iconBgColor: AppColors.stockPurpleBg,
                    title: 'Transaction Statement',
                    subtitle: 'Audited Demat ledger entries, executed trades & debits/credits',
                    onTap: () {
                      Navigator.pop(ctx);
                      _openTransactionStatementScreen();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatementOptionTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.slateGray400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final scrollableBody = RefreshIndicator(
      color: AppColors.primaryBlue,
      onRefresh: _loadPortfolioData,
      child: SingleChildScrollView(
        controller: widget.scrollController ?? _scrollController,
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title Row: My Portfolio + P&L action shortcut
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'My Portfolio',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyText,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Atirath Group Internal Shareholding & Valuation',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _openPlReportScreen,
                icon: const Icon(Icons.trending_up_rounded, size: 14, color: AppColors.primaryBlue),
                label: const Text(
                  'P&L',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  side: const BorderSide(color: AppColors.borderBlueAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  backgroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoadingPortfolio)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: LinearProgressIndicator(
                minHeight: 2,
                backgroundColor: AppColors.softBlueBg,
                color: AppColors.primaryBlue,
              ),
            ),

          // 1. Total Portfolio Hero Card (Figma 7.1)
          _buildPortfolioHeroCard(),
          const SizedBox(height: 16),

          // 2. 4 Quick Sub-Nav Shortcuts (Figma 7.1)
          Row(
            children: [
              _buildSubNavShortcut('Holdings', Icons.pie_chart_rounded, _openHoldingsScreen, AppColors.blueVibrant, AppColors.metricCardBgBlue),
              const SizedBox(width: 8),
              _buildSubNavShortcut('Trades', Icons.history_rounded, _openTradeHistoryScreen, AppColors.stockGreen, AppColors.greenLightTint),
              const SizedBox(width: 8),
              _buildSubNavShortcut('Statements', Icons.receipt_long_rounded, _showStatementsPopup, AppColors.stockPurple, AppColors.stockPurpleBg),
              const SizedBox(width: 8),
              _buildSubNavShortcut('Recent Activities', Icons.notifications_active_outlined, _openRecentActivitiesScreen, AppColors.stockAmber, AppColors.stockAmberBg),
            ],
          ),
          const SizedBox(height: 16),

          // 3. Segmented Navigation Tabs (Figma 7.1 - 7.9)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                ..._tabs.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final label = entry.value;
                  final isSelected = _selectedTab == idx;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(label),
                      selected: isSelected,
                      selectedColor: AppColors.primaryBlue,
                      backgroundColor: Colors.white,
                      showCheckmark: false,
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.navyText,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? AppColors.primaryBlue : AppColors.borderSubtitle,
                        ),
                      ),
                      onSelected: (_) => _switchTab(idx),
                    ),
                  );
                }),
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: const Text('Return Analysis'),
                    selected: false,
                    selectedColor: AppColors.primaryBlue,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.navyText,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(
                        color: AppColors.borderSubtitle,
                      ),
                    ),
                    onSelected: (_) => _openReturnAnalysisScreen(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tab View Content
          if (_selectedTab == 0) _buildOverviewTab(),
          if (_selectedTab == 1) _buildOrdersTab(),
          if (_selectedTab == 2) _buildPositionsTab(),
          if (_selectedTab == 3) _buildAnalyticsTab(),
          if (_selectedTab == 4) _buildPlReportTab(),

          const SizedBox(height: 30),
        ],
      ),
    ),
  );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: widget.onSwitchTab != null
            ? scrollableBody
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: AppColors.scaffoldBg,
                    padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 6.0),
                    child: AppHeaderBar(
                      onSwitchTab: widget.onSwitchTab,
                    ),
                  ),
                  Expanded(child: scrollableBody),
                ],
              ),
      ),
      bottomNavigationBar: widget.onSwitchTab == null
          ? const AppBottomNavBar(currentIndex: 3)
          : null,
    );
  }

  // --- Hero Portfolio Card (Figma 7.1) ---
  Widget _buildPortfolioHeroCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Portfolio Value',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.metricCardBgBlue,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Audited Internal Demat',
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _totalPortfolioValue > 0
                ? '₹${(_totalPortfolioValue / 100000).toStringAsFixed(2)} L'
                : '₹ 0',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
            decoration: BoxDecoration(
              color: _todayChange >= 0 ? AppColors.greenLightTint : AppColors.redLightSurface,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _todayChange >= 0 ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                  size: 18,
                  color: _todayChange >= 0 ? AppColors.stockGreen : AppColors.stockRed,
                ),
                Text(
                  '${_todayChange >= 0 ? "+₹" : "-₹"}${_todayChange.abs().toStringAsFixed(0)} (${_todayChange >= 0 ? "+" : ""}${_todayChangePct.toStringAsFixed(2)}%) Today',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _todayChange >= 0 ? AppColors.stockGreen : AppColors.stockRed,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 14),

          // 4-Pack Stats Grid (Figma 7.1)
          Row(
            children: [
              _buildHeroStat('Invested', _investedCapital > 0 ? '₹${(_investedCapital / 100000).toStringAsFixed(2)} L' : '₹ 0', AppColors.navyText),
              _buildHeroStat('Unrealized P&L', _unrealizedPL != 0 ? '${_unrealizedPL >= 0 ? "+₹" : "-₹"}${(_unrealizedPL.abs() / 100000).toStringAsFixed(2)} L' : '₹ 0', _unrealizedPL >= 0 ? AppColors.stockGreen : AppColors.stockRed),
              _buildHeroStat('Realized P&L', _realizedPL != 0 ? '${_realizedPL >= 0 ? "+₹" : "-₹"}${(_realizedPL.abs() / 100000).toStringAsFixed(2)} L' : '₹ 0', _realizedPL >= 0 ? AppColors.stockGreen : AppColors.stockRed),
              _buildHeroStat('Holdings', '${_holdings.length} Cos', AppColors.primaryBlue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary, letterSpacing: 0.3),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubNavShortcut(String label, IconData icon, VoidCallback onTap, Color iconColor, Color bgColor) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: iconColor, size: 17),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.navyText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // TAB 0: OVERVIEW (Figma 7.1)
  // ===========================================================================
  Widget _buildOverviewTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Company Allocation Pie Chart Card (Figma 7.1)
        InkWell(
          onTap: _openHoldingsScreen,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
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
                    Row(
                      children: const [
                        Icon(Icons.pie_chart_rounded, size: 18, color: AppColors.primaryBlue),
                        SizedBox(width: 6),
                        Text('Portfolio Allocation', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                      ],
                    ),
                    GestureDetector(
                      onTap: _openHoldingsScreen,
                      child: const Text('Full View →', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_allocations.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        'No company allocations yet.',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Pie / Donut Chart Graphic
                      SizedBox(
                        width: 115,
                        height: 115,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(115, 115),
                              painter: _PortfolioPieChartPainter(allocations: _allocations),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${_allocations.length}',
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.navyText,
                                    height: 1.1,
                                  ),
                                ),
                                const Text(
                                  'holdings',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Legend items
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: _allocations.map((item) {
                            final col = (item['color'] as Color?) ?? AppColors.primaryBlue;
                            final pct = (item['pct'] as num?)?.toDouble() ?? 0.0;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3.5),
                              child: Row(
                                children: [
                                  Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: col,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item['label']?.toString() ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.navyText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${pct.toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                      fontSize: 12,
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
        ),
        const SizedBox(height: 16),

        // Holdings Preview Section (Figma 7.1)
        Container(
          padding: const EdgeInsets.all(16),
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
                  const Text('Holdings Snapshot', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                  GestureDetector(
                    onTap: _openHoldingsScreen,
                    child: Text('View All (${_holdings.length}) →', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_holdings.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No active shareholdings yet.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                )
              else
                ..._holdings.map((h) {
                final stock = h['stock'] as Stock;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => _openStockDetails(stock),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: stock.iconBgColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(stock.icon, color: stock.iconColor, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(h['symbol'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.navyText)),
                                const SizedBox(height: 1),
                                Text('${h['shares']} shares', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('₹${((h['currentValue'] as double) / 100000).toStringAsFixed(2)} L', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.navyText)),
                              const SizedBox(height: 1),
                              Text('+${(h['plPct'] as double).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.stockGreen)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Recent Transactions (from Home Dashboard)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Transactions',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.navyText,
              ),
            ),
            if (_recentTransactions.isNotEmpty)
              GestureDetector(
                onTap: _openRecentTransactions,
                child: const Text(
                  'View All →',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (_recentTransactions.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderSubtle, width: 1.2),
            ),
            child: const Center(
              child: Text(
                'Loading Transactions',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          )
        else
          ..._recentTransactions.map((txn) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: _buildTransactionItem(
              isBuy: txn.isBuy,
              type: txn.type,
              company: txn.company,
              shares: txn.shares,
              price: txn.price,
              total: txn.total,
              date: txn.date,
              status: txn.status,
            ),
          )),
        const SizedBox(height: 16),

        // Top Gainers & Top Losers (from Invested Holdings)
        _buildTopGainersAndLosersSection(),
        const SizedBox(height: 16),

        // Demat & Statements Snapshot (Figma 7.1)
        Container(
          padding: const EdgeInsets.all(16),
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
                  const Text('Demat & Ledger', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                  GestureDetector(
                    onTap: _showStatementsPopup,
                    child: const Text('View Statements →', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.metricCardBgBlue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.receipt_long_rounded, color: AppColors.primaryBlue, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Demat IN-DP-882109', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                          const SizedBox(height: 2),
                          Text(
                            'Audited Closing: ${_portfolioData?.formattedTotalPortfolioValue ?? "₹ 0"} · ${_holdings.length} Holdings',
                            style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _showStatementsPopup,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        side: const BorderSide(color: AppColors.borderBlueAccent),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: const Text('Open', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopGainersAndLosersSection() {
    final gainers = _investedGainers;
    final losers = _investedLosers;
    final topGainer = gainers.isNotEmpty ? gainers.first : null;
    final topLoser = losers.isNotEmpty ? losers.first : null;

    return Container(
      padding: const EdgeInsets.all(16),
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
                'Top Gainers & Top Losers',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navyText),
              ),
              GestureDetector(
                onTap: _openHoldingsScreen,
                child: const Text(
                  'View All →',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (topGainer != null && topLoser != null) ...[
            Row(
              children: [
                Expanded(
                  child: _buildHoldingMoverCard(
                    title: 'Top Gainer',
                    holding: topGainer,
                    isGainer: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildHoldingMoverCard(
                    title: 'Top Loser',
                    holding: topLoser,
                    isGainer: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          const Text(
            'HOLDINGS PERFORMANCE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),

          ..._holdings.map((h) {
            final stock = h['stock'] as Stock;
            final plPct = h['plPct'] as double;
            final isPositive = plPct >= 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                onTap: () => _openStockDetails(stock),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: isPositive ? AppColors.greenLightTint : AppColors.redLightSurface,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                          color: isPositive ? AppColors.stockGreen : AppColors.stockRed,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h['symbol'] as String,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navyText,
                              ),
                            ),
                            Text(
                              '${h['shares']} shares',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${((h['currentValue'] as double) / 100000).toStringAsFixed(2)} L',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyText,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            '${isPositive ? '+' : ''}${plPct.toStringAsFixed(2)}%',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: isPositive ? AppColors.stockGreen : AppColors.stockRed,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildHoldingMoverCard({
    required String title,
    required Map<String, dynamic> holding,
    required bool isGainer,
  }) {
    final plPct = holding['plPct'] as double;
    final color = isGainer ? AppColors.stockGreen : AppColors.stockRed;
    final bgColor = isGainer ? AppColors.greenLightTint : AppColors.redLightSurface;
    final borderColor = isGainer ? AppColors.greenSoftBorder : AppColors.redSoftBorder;

    return InkWell(
      onTap: () => _openPortfolioGainersLosers(isGainer: isGainer),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                    letterSpacing: 0.2,
                  ),
                ),
                Icon(
                  isGainer ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                  size: 13,
                  color: color,
                ),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    holding['symbol'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navyText,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${isGainer ? '+' : ''}${plPct.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '₹${((holding['currentValue'] as double) / 100000).toStringAsFixed(2)} L · ${holding['shares']} sh',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // TAB 2: ORDERS (Figma 7.3)
  // ===========================================================================
  Widget _buildOrdersTab() {
    final currentFilter = _orderFilters[_orderFilterIndex];
    final filtered = _orders.where((o) {
      final status = (o['status'] ?? '').toString();
      return _matchesOrderStatus(status, currentFilter);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Filter Chips (Figma 7.3) with live counts
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: _orderFilters.asMap().entries.map((entry) {
              final idx = entry.key;
              final label = entry.value;
              final isSelected = _orderFilterIndex == idx;
              final count = _orders.where((o) => _matchesOrderStatus((o['status'] ?? '').toString(), label)).length;

              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(
                    count > 0 ? '$label ($count)' : label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.navyText,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.primaryBlue,
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: isSelected ? AppColors.primaryBlue : AppColors.borderSubtle),
                  ),
                  onSelected: (_) => setState(() => _orderFilterIndex = idx),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle, width: 1.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.metricCardBgBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.receipt_long_outlined, color: AppColors.primaryBlue, size: 24),
                ),
                const SizedBox(height: 12),
                Text(
                  _orderFilterIndex == 0
                      ? 'No orders found'
                      : 'No ${_orderFilters[_orderFilterIndex].toLowerCase()} orders',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navyText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _orderFilterIndex == 0
                      ? 'You have not placed any orders yet.'
                      : 'There are no orders matching "${_orderFilters[_orderFilterIndex]}" in your portfolio.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          ...filtered.map((order) {
            final isBuy = order['type'].toString().toLowerCase() == 'buy';
            final num price = (order['price'] is num)
                ? (order['price'] as num)
                : (double.tryParse(order['price'].toString()) ?? 0.0);
            final num total = (order['total'] is num)
                ? (order['total'] as num)
                : (double.tryParse(order['total'].toString()) ?? (price * (order['qty'] as num? ?? 1)));
            final statusStr = (order['status'] ?? '').toString();

            Color statusBgColor = AppColors.metricCardBgBlue;
            Color statusTextColor = AppColors.primaryBlue;
            if (_matchesOrderStatus(statusStr, 'Completed')) {
              statusBgColor = AppColors.greenLightTint;
              statusTextColor = AppColors.stockGreen;
            } else if (_matchesOrderStatus(statusStr, 'Cancelled')) {
              statusBgColor = AppColors.redLightSurface;
              statusTextColor = AppColors.stockRed;
            } else if (_matchesOrderStatus(statusStr, 'Open')) {
              statusBgColor = AppColors.stockAmberBg;
              statusTextColor = AppColors.deepAmber;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: isBuy ? AppColors.greenLightTint : AppColors.redLightSurface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isBuy ? 'BUY' : 'SELL',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: isBuy ? AppColors.stockGreen : AppColors.stockRed,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (order['company'] ?? '').toString(),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${order['qty']} shares @ ₹${price.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${total.toStringAsFixed(0)}',
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.navyText),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusBgColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          statusStr.isNotEmpty ? statusStr.toUpperCase() : 'PENDING',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: statusTextColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (order['date'] ?? '-').toString(),
                        style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  // ===========================================================================
  // TAB 3: POSITIONS (Figma 7.4)
  // ===========================================================================
  Widget _buildPositionsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Summary Cards: Open Positions, In Negotiation, In Escrow (Figma 7.4)
        Row(
          children: [
            _buildPositionKpi('Open Positions', '${_holdings.length}', AppColors.primaryBlue),
            const SizedBox(width: 10),
            _buildPositionKpi('In Negotiation', '${_portfolioData?.orders.where((o) => o.status.toLowerCase().contains("negotiat")).length ?? 0}', AppColors.stockPurple),
            const SizedBox(width: 10),
            _buildPositionKpi('In Escrow', '${_portfolioData?.orders.where((o) => o.status.toLowerCase().contains("escrow")).length ?? 0}', AppColors.stockAmber),
          ],
        ),
        const SizedBox(height: 16),

        if (_holdings.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle, width: 1.2),
            ),
            alignment: Alignment.center,
            child: const Text(
              'No open positions currently.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          )
        else
          ..._holdings.map((h) {
          final stock = h['stock'] as Stock;
          final double dayPnl = (h['currentValue'] as double) * (stock.changePercent / 100);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle, width: 1.2),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(h['symbol'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primaryBlue)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${h['shares']} shares',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('₹${((h['currentValue'] as double) / 100000).toStringAsFixed(2)} L', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.navyText)),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildColStat('Day P&L', '${dayPnl >= 0 ? '+' : ''}₹${dayPnl.toStringAsFixed(0)}', color: dayPnl >= 0 ? AppColors.stockGreen : AppColors.stockRed),
                    _buildColStat('Invested', '₹${((h['shares'] as int) * (h['avgPrice'] as double) / 1000).toStringAsFixed(0)} K'),
                    _buildColStat('Overall P&L', '+₹${((h['pl'] as double) / 1000).toStringAsFixed(1)} K', color: AppColors.stockGreen),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ===========================================================================
  // TAB 4: ANALYTICS (Figma 7.6)
  // ===========================================================================
  ({List<double> values, List<String> labels}) _buildAnalyticsPerformanceSeries() {
    final data = _portfolioData;
    if (data == null) return (values: const [], labels: const []);
    if (data.performanceValues.isNotEmpty) {
      final labels = data.performanceLabels.length == data.performanceValues.length
          ? data.performanceLabels
          : List.generate(data.performanceValues.length, (i) => 'P${i + 1}');
      return (values: data.performanceValues, labels: labels);
    }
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
    if (data.investedCapital > 0 || data.totalPortfolioValue > 0) {
      return (
        values: [data.investedCapital, data.totalPortfolioValue],
        labels: const ['Invested', 'Current'],
      );
    }
    return (values: const [], labels: const []);
  }

  Widget _buildAnalyticsTab() {
    final perf = _buildAnalyticsPerformanceSeries();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Performance Chart Card (Figma 7.6)
        Container(
          padding: const EdgeInsets.all(16),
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
                  const Text('Performance', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildAnalyticsChartModeBtn(
                          icon: Icons.candlestick_chart_rounded,
                          mode: PortfolioAnalyticsChartMode.candlestick,
                          tooltip: 'Candlestick',
                        ),
                        _buildAnalyticsChartModeBtn(
                          icon: Icons.show_chart_rounded,
                          mode: PortfolioAnalyticsChartMode.line,
                          tooltip: 'Line',
                        ),
                        _buildAnalyticsChartModeBtn(
                          icon: Icons.bar_chart_rounded,
                          mode: PortfolioAnalyticsChartMode.bar,
                          tooltip: 'Bar Graph',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (perf.values.isEmpty)
                const SizedBox(
                  height: 90,
                  child: Center(
                    child: Text(
                      'No performance data available',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                )
              else ...[
                SizedBox(
                  height: 90,
                  width: double.infinity,
                  child: ClipRect(
                    child: CustomPaint(
                      painter: _AnalyticsChartPainter(
                        mode: _analyticsChartMode,
                        values: perf.values,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: perf.labels
                      .map((lbl) => Text(lbl, style: const TextStyle(fontSize: 9.5, color: AppColors.textSecondary)))
                      .toList(),
                ),
              ],
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Overall Return: ${_portfolioData?.formattedTotalGainLossPct ?? "+0.00%"}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: (_portfolioData?.totalGainLossPositive ?? true) ? AppColors.stockGreen : AppColors.stockRed,
                    ),
                  ),
                  Text(
                    '${_portfolioData?.formattedUnrealizedPL ?? "+₹0"} Gain',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: (_portfolioData?.unrealizedPLPositive ?? true) ? AppColors.stockGreen : AppColors.stockRed,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Company Concentration Donut (Figma 7.6)
        InkWell(
          onTap: _openHoldingsScreen,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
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
                    const Text('Company Concentration', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                    const Text('View Holdings →', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                  ],
                ),
                const SizedBox(height: 14),
                ..._allocations.map((a) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        Container(width: 10, height: 10, decoration: BoxDecoration(color: a['color'] as Color, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('${a['label']} — ${a['name']}', style: const TextStyle(fontSize: 12, color: AppColors.navyText, fontWeight: FontWeight.w500)),
                        ),
                        Text('${a['pct']}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  double _getRealizedPlForPeriod(int periodIdx) {
    return _portfolioData?.realizedPL ?? 0.0;
  }

  double _getUnrealizedPlForPeriod(int periodIdx) {
    return _portfolioData?.unrealizedPL ?? 0.0;
  }

  int _getClosedTradesForPeriod(int periodIdx) {
    return _portfolioData?.orders
            .where((o) =>
                o.status.toLowerCase() == "settled" ||
                o.status.toLowerCase() == "filled" ||
                o.status.toLowerCase() == "executed")
            .length ??
        0;
  }

  int _getOpenPositionsForPeriod(int periodIdx) {
    return _holdings.length;
  }

  String _formatPlAmount(double val) {
    final isPos = val >= 0;
    final absVal = val.abs();
    if (absVal >= 100000) {
      return '${isPos ? "+" : "-"}₹${(absVal / 100000).toStringAsFixed(2)} L';
    }
    if (absVal >= 1000) {
      return '${isPos ? "+" : "-"}₹${(absVal / 1000).toStringAsFixed(1)} K';
    }
    return '${isPos ? "+" : "-"}₹${absVal.toStringAsFixed(0)}';
  }

  List<Map<String, dynamic>> _getFilteredPlHoldings(int periodIdx, int segmentIdx) {
    final List<Map<String, dynamic>> base = _holdings;

    if (segmentIdx == 1) { // Profit only
      return base.where((h) => ((h['pl'] as num?)?.toDouble() ?? 0.0) >= 0).toList();
    }
    if (segmentIdx == 2) { // Loss only
      return base.where((h) => ((h['pl'] as num?)?.toDouble() ?? 0.0) < 0).toList();
    }
    return base;
  }

  // ===========================================================================
  // TAB 5: P&L REPORT (Figma 7.7)
  // ===========================================================================
  Widget _buildPlReportTab() {
    final realizedVal = _getRealizedPlForPeriod(_plPeriodIndex);
    final unrealizedVal = _getUnrealizedPlForPeriod(_plPeriodIndex);
    final closedTrades = _getClosedTradesForPeriod(_plPeriodIndex);
    final openPositions = _getOpenPositionsForPeriod(_plPeriodIndex);

    final allHoldingsForPeriod = _getFilteredPlHoldings(_plPeriodIndex, 0);
    final profitCount = allHoldingsForPeriod.where((h) => ((h['pl'] as num?)?.toDouble() ?? 0.0) >= 0).length;
    final lossCount = allHoldingsForPeriod.where((h) => ((h['pl'] as num?)?.toDouble() ?? 0.0) < 0).length;

    final displayHoldings = _getFilteredPlHoldings(_plPeriodIndex, _plSegmentIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Period Selectors
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: _plPeriods.asMap().entries.map((entry) {
              final idx = entry.key;
              final label = entry.value;
              final isSel = _plPeriodIndex == idx;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(label),
                  selected: isSel,
                  selectedColor: AppColors.primaryBlue,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(fontSize: 11.5, fontWeight: isSel ? FontWeight.w700 : FontWeight.w500, color: isSel ? Colors.white : AppColors.navyText),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: isSel ? AppColors.primaryBlue : AppColors.borderSubtle)),
                  onSelected: (_) => setState(() => _plPeriodIndex = idx),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),

        // Realized vs Unrealized Cards (Figma 7.7)
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderSubtle)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('REALIZED P&L', style: TextStyle(fontSize: 9, color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      _formatPlAmount(realizedVal),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: realizedVal >= 0 ? AppColors.stockGreen : AppColors.stockRed,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$closedTrades closed trades',
                      style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.borderSubtle)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('UNREALIZED P&L', style: TextStyle(fontSize: 9, color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      _formatPlAmount(unrealizedVal),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: unrealizedVal >= 0 ? AppColors.stockGreen : AppColors.stockRed,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$openPositions open positions',
                      style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Company-wise P&L breakdown table with Segment Filter
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderSubtle, width: 1.2)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text('Company-wise P&L', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                  ),
                  const SizedBox(width: 8),
                  // Segment Filters (All / Profit / Loss)
                  Row(
                    children: _plSegments.asMap().entries.map((entry) {
                      final sIdx = entry.key;
                      final sLabel = entry.value;
                      final isSel = _plSegmentIndex == sIdx;
                      final count = sIdx == 0
                          ? allHoldingsForPeriod.length
                          : (sIdx == 1 ? profitCount : lossCount);

                      return Padding(
                        padding: const EdgeInsets.only(left: 4.0),
                        child: InkWell(
                          onTap: () => setState(() => _plSegmentIndex = sIdx),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: isSel ? AppColors.primaryBlue : AppColors.metricCardBgBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$sLabel ($count)',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: isSel ? FontWeight.w700 : FontWeight.w600,
                                color: isSel ? Colors.white : AppColors.primaryBlue,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (displayHoldings.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  alignment: Alignment.center,
                  child: Text(
                    'No ${_plSegments[_plSegmentIndex].toLowerCase()} holdings found for ${_plPeriods[_plPeriodIndex]}.',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                )
              else
                ...displayHoldings.map((h) {
                  final num pl = (h['pl'] is num) ? (h['pl'] as num) : 0.0;
                  final num plPct = (h['plPct'] is num) ? (h['plPct'] as num) : 0.0;
                  final isPos = pl >= 0;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h['symbol'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                            Text('${h['shares']} shares', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${isPos ? "+" : "-"}₹${(pl.abs() / 1000).toStringAsFixed(1)} K',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: isPos ? AppColors.stockGreen : AppColors.stockRed,
                              ),
                            ),
                            Text(
                              '${isPos ? "+" : ""}${plPct.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isPos ? AppColors.stockGreen : AppColors.stockRed,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // --- Helper Widget Builders ---

  Widget _buildColStat(String label, String value, {Color? color}) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 9.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color ?? AppColors.navyText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPositionKpi(String label, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        ),
        child: Column(
          children: [
            Text(count, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem({
    required bool isBuy,
    required String type,
    required String company,
    required int shares,
    required double price,
    required String total,
    required String date,
    required String status,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isBuy ? AppColors.greenLightTint : AppColors.redLightSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isBuy ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              color: isBuy ? AppColors.stockGreen : AppColors.stockRed,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '$type ',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyText,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        company,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '$shares shares @ ₹${price.toStringAsFixed(2)}',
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  total,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navyText,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                date,
                style: const TextStyle(
                  fontSize: 9.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Analytics Chart Painter (supports Candlestick, Line, and Bar Graph variations)
class _AnalyticsChartPainter extends CustomPainter {
  final PortfolioAnalyticsChartMode mode;
  final List<double> values;

  _AnalyticsChartPainter({required this.mode, required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 0 || size.height <= 0) return;

    final double minVal = values.reduce(math.min);
    final double maxVal = values.reduce(math.max);
    final double pad = (maxVal - minVal > 0) ? (maxVal - minVal) * 0.15 : (maxVal.abs() > 0 ? maxVal.abs() * 0.05 : 1.0);
    final double chartMin = minVal - pad;
    final double chartMax = maxVal + pad;
    final double range = (chartMax - chartMin > 0) ? (chartMax - chartMin) : 1.0;

    double getY(double v) {
      return (size.height - (((v - chartMin) / range) * size.height)).clamp(4.0, size.height - 4.0);
    }

    if (mode == PortfolioAnalyticsChartMode.line) {
      final step = values.length > 1 ? size.width / (values.length - 1) : size.width;
      final points = List.generate(
        values.length,
        (i) => Offset(values.length > 1 ? i * step : size.width / 2, getY(values[i])),
      );

      if (points.length > 1) {
        final path = Path()..moveTo(points.first.dx, points.first.dy);
        for (int i = 1; i < points.length; i++) {
          path.lineTo(points[i].dx, points[i].dy);
        }

        final fillPath = Path.from(path)
          ..lineTo(points.last.dx, size.height)
          ..lineTo(points.first.dx, size.height)
          ..close();

        final fillPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryBlue.withValues(alpha: 0.25), AppColors.primaryBlue.withValues(alpha: 0.0)],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

        canvas.drawPath(fillPath, fillPaint);

        final linePaint = Paint()
          ..color = AppColors.primaryBlue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;

        canvas.drawPath(path, linePaint);
      }
      canvas.drawCircle(points.last, 4.0, Paint()..color = AppColors.primaryBlue);
    } else if (mode == PortfolioAnalyticsChartMode.candlestick) {
      final candleStep = size.width / values.length;
      final candleWidth = (candleStep * 0.48).clamp(2.0, math.min<double>(18.0, candleStep * 0.72));

      for (int i = 0; i < values.length; i++) {
        final close = values[i];
        final open = i > 0 ? values[i - 1] : close;
        final delta = (chartMax - chartMin) * 0.04;
        final high = math.max(open, close) + delta;
        final low = math.min(open, close) - delta;

        final isBullish = close >= open;
        final candleColor = isBullish ? AppColors.stockGreen : AppColors.stockRed;

        final x = (i * candleStep) + (candleStep / 2);
        final yOpen = getY(open);
        final yClose = getY(close);
        final yHigh = getY(high);
        final yLow = getY(low);

        canvas.drawLine(
          Offset(x, yLow),
          Offset(x, yHigh),
          Paint()
            ..color = candleColor
            ..strokeWidth = 1.5,
        );

        final top = math.min(yOpen, yClose);
        final bottom = math.max(yOpen, yClose);
        final height = math.max(bottom - top, 2.5);

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - candleWidth / 2, top, candleWidth, height),
            const Radius.circular(2),
          ),
          Paint()..color = candleColor,
        );
      }
    } else if (mode == PortfolioAnalyticsChartMode.bar) {
      final barStep = size.width / values.length;
      final barWidth = (barStep * 0.52).clamp(2.0, math.min<double>(22.0, barStep * 0.75));

      for (int i = 0; i < values.length; i++) {
        final x = (i * barStep) + (barStep / 2) - (barWidth / 2);
        final top = getY(values[i]);
        final barHeight = math.max(size.height - top, 4.0);

        final rrect = RRect.fromRectAndCorners(
          Rect.fromLTWH(x, size.height - barHeight, barWidth, barHeight),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        );

        canvas.drawRRect(
          rrect,
          Paint()..color = AppColors.primaryBlue.withValues(alpha: 0.85),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AnalyticsChartPainter oldDelegate) =>
      oldDelegate.mode != mode || oldDelegate.values != values;
}

/// Pie / Donut Chart Painter for Portfolio Allocation
class _PortfolioPieChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> allocations;

  const _PortfolioPieChartPainter({required this.allocations});

  @override
  void paint(Canvas canvas, Size size) {
    if (allocations.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    double startAngle = -math.pi / 2;

    final total = allocations.fold<double>(
      0.0,
      (sum, item) => sum + ((item['pct'] as num?)?.toDouble() ?? (item['value'] as num?)?.toDouble() ?? 0.0),
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22.0
      ..strokeCap = StrokeCap.butt;

    for (final item in allocations) {
      final val = ((item['pct'] as num?)?.toDouble() ?? (item['value'] as num?)?.toDouble() ?? 0.0);
      if (val <= 0) continue;
      final sweepAngle = total > 0 ? (val / total * 2 * math.pi) : 0.0;
      paint.color = (item['color'] as Color?) ?? AppColors.primaryBlue;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 11),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _PortfolioPieChartPainter oldDelegate) => true;
}

class _PortfolioGainersLosersScreen extends StatefulWidget {
  final bool isGainer;
  final List<Map<String, dynamic>> gainers;
  final List<Map<String, dynamic>> losers;

  const _PortfolioGainersLosersScreen({
    required this.isGainer,
    required this.gainers,
    required this.losers,
  });

  @override
  State<_PortfolioGainersLosersScreen> createState() =>
      _PortfolioGainersLosersScreenState();
}

class _PortfolioGainersLosersScreenState
    extends State<_PortfolioGainersLosersScreen> {
  late bool _isGainerSelected;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _isGainerSelected = widget.isGainer;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredHoldings {
    final source = _isGainerSelected ? widget.gainers : widget.losers;
    if (_searchQuery.trim().isEmpty) return source;
    final q = _searchQuery.toLowerCase();
    return source.where((h) {
      final symbol = (h['symbol'] ?? '').toString().toLowerCase();
      final name = (h['name'] ?? '').toString().toLowerCase();
      return symbol.contains(q) || name.contains(q);
    }).toList();
  }

  void _openHoldingDetails(Stock stock) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CompanyDetailsScreen(stock: stock),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final holdings = _filteredHoldings;
    final title = _isGainerSelected ? 'Top Gainers' : 'Top Losers';
    final accentColor =
        _isGainerSelected ? AppColors.stockGreen : AppColors.stockRed;
    final accentBg =
        _isGainerSelected ? AppColors.greenLightTint : AppColors.redLightSurface;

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
                '${holdings.length} Holdings',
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
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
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
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _isGainerSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: _isGainerSelected
                                  ? [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.05),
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
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: !_isGainerSelected
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: !_isGainerSelected
                                  ? [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.05),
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
                    style:
                        const TextStyle(fontSize: 13, color: AppColors.navyText),
                    decoration: InputDecoration(
                      hintText: _isGainerSelected
                          ? 'Search top gainers...'
                          : 'Search top losers...',
                      hintStyle: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                      prefixIcon: const Icon(Icons.search,
                          size: 18, color: AppColors.textSecondary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear,
                                  size: 16, color: AppColors.textSecondary),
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
          Expanded(
            child: holdings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 48, color: AppColors.neutralIcon),
                        const SizedBox(height: 10),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'No holdings found for "$_searchQuery"'
                              : 'No holdings in this category',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    itemCount: holdings.length,
                    itemBuilder: (context, index) {
                      final h = holdings[index];
                      final stock = h['stock'] as Stock;
                      final symbol = (h['symbol'] ?? stock.symbol).toString();
                      final name = (h['name'] ?? stock.name).toString();
                      final shares = h['shares'] ?? 0;
                      final currentPrice =
                          (h['currentPrice'] as num?)?.toDouble() ??
                              stock.price;
                      final currentValue =
                          (h['currentValue'] as num?)?.toDouble() ?? 0.0;
                      final plPct = (h['plPct'] as num?)?.toDouble() ?? 0.0;
                      final isPositive = plPct >= 0;
                      final changeColor = isPositive
                          ? AppColors.stockGreen
                          : AppColors.stockRed;
                      final changeBg = isPositive
                          ? AppColors.greenLightTint
                          : AppColors.redLightSurface;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppColors.borderSubtle, width: 1.2),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _openHoldingDetails(stock),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: AppColors.metricCardBgBlue,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                          color: AppColors.borderBlueLight),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      symbol,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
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
                                          '$shares shares · Val: ₹${(currentValue / 100000).toStringAsFixed(2)} L',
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
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${currentPrice.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.navyText,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2.5),
                                        decoration: BoxDecoration(
                                          color: changeBg,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          '${isPositive ? '+' : ''}${plPct.toStringAsFixed(2)}%',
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
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
