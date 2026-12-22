import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../models/stock_model.dart';
import '../widgets/app_header_bar.dart';
import '../widgets/app_bottom_nav_bar.dart';
import 'company_details_screen.dart';
import 'group_companies_screen.dart';
import 'trade_screen.dart';
import 'negotiation_screen.dart';
import 'escrow_screen.dart';
import 'notification_center_screen.dart';
import 'my_orders_screen.dart';
import 'portfolio_overview_screen.dart';
import 'my_holdings_screen.dart';
import 'trade_history_screen.dart';
import 'pending_actions_screen.dart';
import 'profile_screen.dart';
import 'kyc_screen.dart';
import '../models/mobile_dashboard_models.dart';
import '../models/mobile_action_models.dart';
import '../models/mobile_portfolio_models.dart';
import '../models/mobile_trade_models.dart';
import '../models/mobile_trade_history_models.dart';
import '../models/api_response_model.dart';
import '../services/mobile_dashboard_api_service.dart';
import '../services/mobile_action_api_service.dart';
import '../services/mobile_portfolio_api_service.dart';
import '../services/mobile_trade_api_service.dart';

class HomeDashboardScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;
  final ScrollController? scrollController;

  const HomeDashboardScreen({
    super.key,
    this.onSwitchTab,
    this.scrollController,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  MobileDashboardData? _dashboardData;
  List<MobileOrderRowModel> _tradeHistoryOrders = const [];
  int? _tradeHistoryCount;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final results = await Future.wait([
        MobileDashboardApiService.instance.getMobileDashboard(),
        MobileActionApiService.instance.getMobileActions(),
        MobilePortfolioApiService.instance.getMobilePortfolio(),
        MobileTradeApiService.instance.getMobileMyOrders(size: 100),
        MobileTradeApiService.instance.getTradeOrders(),
        MobilePortfolioApiService.instance.getTradeHistory(page: 0, size: 10),
      ]);

      if (!mounted) return;

      final dashboardResp = results[0] as ApiResponse<MobileDashboardData>;
      final actionsResp = results[1] as ApiResponse<MobileActionsPageData>;
      final portfolioResp = results[2] as ApiResponse<MobilePortfolioData>;
      final myOrdersResp = results[3] as ApiResponse<MobileMyOrdersData>;
      final tradeOrdersResp = results[4] as ApiResponse<List<MobileOrderCardData>>;
      final tradeHistoryResp = results[5] as ApiResponse<TradeHistoryPageData>;

      var dashboardData = (dashboardResp.success && dashboardResp.data != null)
          ? dashboardResp.data!
          : (_dashboardData ?? MobileDashboardData.fallback(
              name: AuthService.instance.currentUser.fullName,
            ));

      // Deliver complete real pending actions from dedicated GET /api/v1/actions/mobile
      if (actionsResp.success && actionsResp.data != null && actionsResp.data!.actions.isNotEmpty) {
        final actionModels = actionsResp.data!.actions
            .map((a) => MobilePendingActionModel.fromActionItem(a))
            .toList();

        dashboardData = dashboardData.copyWith(
          pendingActionsCount: actionsResp.data!.totalCount > 0
              ? actionsResp.data!.totalCount
              : actionModels.length,
          pendingActions: actionModels,
        );
      }

      // Keep the View Orders pending action count aligned with MyOrdersScreen
      final mergedOrders = MobileTradeApiService.mergeOrderSources(
        myOrdersResp: myOrdersResp,
        tradeOrdersResp: tradeOrdersResp,
        portfolioResp: portfolioResp,
      );
      if (mergedOrders != null && dashboardData.pendingActions.isNotEmpty) {
        final ordersCount = mergedOrders.length;
        dashboardData = dashboardData.copyWith(
          pendingActions: dashboardData.pendingActions
              .map((a) => isOrdersPendingAction(
                    targetRoute: a.targetRoute,
                    title: a.title,
                    actionLabel: a.actionText,
                  )
                      ? a.copyWith(
                          title: formatOrderCountActionTitle(a.title, ordersCount),
                        )
                      : a)
              .toList(),
        );
      }

      setState(() {
        _dashboardData = dashboardData;
        if (portfolioResp.success && portfolioResp.data != null) {
          _tradeHistoryOrders = portfolioResp.data!.orders;
        }
        if (tradeHistoryResp.success && tradeHistoryResp.data != null) {
          final historyData = tradeHistoryResp.data!;
          _tradeHistoryCount = historyData.pagination.totalElements > 0
              ? historyData.pagination.totalElements
              : (historyData.summaryKpis.totalTrades > 0
                  ? historyData.summaryKpis.totalTrades
                  : historyData.trades.length);
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _dashboardData ??= MobileDashboardData.fallback(
            name: AuthService.instance.currentUser.fullName,
          );
        });
      }
    }
  }

  void _handlePendingActionRoute(MobilePendingActionModel action) {
    final r = action.targetRoute.toUpperCase();
    final t = action.title.toUpperCase();
    final a = action.actionText.toUpperCase();
    if (r.contains('ESCROW') || r.contains('SETTLE')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const EscrowScreen()),
      ).then((_) => _loadDashboardData());
    } else if (r.contains('NEGOTIAT') || r.contains('OFFER')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NegotiationScreen()),
      ).then((_) => _loadDashboardData());
    } else if (r.contains('KYC')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const KycScreen()),
      ).then((_) => _loadDashboardData());
    } else if (r.contains('NOTIF') || r.contains('ALERT') || t.contains('NOTIF') || t.contains('ALERT') || a.contains('ALERT')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NotificationCenterScreen()),
      ).then((_) => _loadDashboardData());
    } else if (r.contains('ORDER') || t.contains('ORDER') || a.contains('ORDER')) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
      ).then((_) => _loadDashboardData());
    } else if (r.contains('TRADE')) {
      widget.onSwitchTab?.call(2);
    } else {
      _openPendingActions();
    }
  }

  void _openStockDetails(Stock stock) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CompanyDetailsScreen(stock: stock),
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

  void _openPortfolioOverview() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PortfolioOverviewScreen(),
      ),
    );
  }

  void _openMyHoldings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const MyHoldingsScreen(),
      ),
    );
  }

  void _openTradeHistoryScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TradeHistoryScreen(onSwitchTab: widget.onSwitchTab),
      ),
    );
  }

  void _openPendingActions() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PendingActionsScreen(),
      ),
    ).then((_) => _loadDashboardData());
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const NotificationCenterScreen(),
      ),
    );
  }

  void _openProfile() {
    if (widget.onSwitchTab != null) {
      widget.onSwitchTab!(5);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AuthService.instance,
      builder: (context, _) {
        final user = AuthService.instance.currentUser;
        final data = _dashboardData ?? MobileDashboardData.fallback(name: user.fullName);
        final marketStocks = data.marketStocks;

        return LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final double horizontalPadding = screenWidth < 360
                ? 12.0
                : (screenWidth < 400 ? 16.0 : 20.0);
            final double quickActionGap = screenWidth < 360 ? 6.0 : 10.0;
            final double holdingCardGap = screenWidth < 360 ? 8.0 : 12.0;

            final scrollableBody = Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: RefreshIndicator(
                  color: AppColors.primaryBlue,
                  onRefresh: _loadDashboardData,
                  child: SingleChildScrollView(
                    controller: widget.scrollController,
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 8.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Greeting & Platform Subtitle (Figma 2.1)
                        Text(
                          data.greeting,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          data.userName.isNotEmpty ? data.userName : user.fullName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navyText,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          data.platformSubtitle,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 1. Total Portfolio Value Hero Card (Figma 2.1)
                        InkWell(
                          onTap: _openPortfolioOverview,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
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
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Row(
                                      children: const [
                                        Text(
                                          'Overview',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryBlue,
                                          ),
                                        ),
                                        SizedBox(width: 2),
                                        Icon(Icons.chevron_right, size: 14, color: AppColors.primaryBlue),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  data.formattedTotalValue,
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
                                    color: data.dayChangePositive
                                        ? AppColors.greenLightTint
                                        : AppColors.redLightSurface,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        data.dayChangePositive
                                            ? Icons.arrow_drop_up
                                            : Icons.arrow_drop_down,
                                        size: 18,
                                        color: data.dayChangePositive
                                            ? AppColors.stockGreen
                                            : AppColors.stockRed,
                                      ),
                                      Text(
                                        '${data.formattedDayChange} (${data.formattedDayChangePercent}) Today',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: data.dayChangePositive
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

                                // 3-Metrics Split: Invested, Unrealized P&L, Realized P&L
                                Row(
                                  children: [
                                    _buildHeroSubMetric(
                                      'Invested',
                                      data.formattedInvestedValue,
                                      AppColors.navyText,
                                    ),
                                    _buildHeroSubMetric(
                                      'Unrealized P&L',
                                      data.formattedUnrealizedPnL,
                                      data.unrealizedPnLPositive
                                          ? AppColors.stockGreen
                                          : AppColors.stockRed,
                                    ),
                                    _buildHeroSubMetric(
                                      'Realized P&L',
                                      data.formattedRealizedPnL,
                                      data.realizedPnLPositive
                                          ? AppColors.stockGreen
                                          : AppColors.stockRed,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 2. Quick Action Grid (4 Key Shortcuts) (Figma 2.1)
                        Row(
                          children: [
                            _buildQuickActionBtn(
                              icon: Icons.trending_up,
                              color: AppColors.stockGreen,
                              bg: AppColors.greenLightTint,
                              label: 'Buy',
                              onTap: () {
                                if (widget.onSwitchTab != null) {
                                  widget.onSwitchTab!(2);
                                } else {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const TradeScreen(initialIsBuy: true)),
                                  );
                                }
                              },
                            ),
                            SizedBox(width: quickActionGap),
                            _buildQuickActionBtn(
                              icon: Icons.trending_down,
                              color: AppColors.stockRed,
                              bg: AppColors.redLightSurface,
                              label: 'Sell',
                              onTap: () {
                                if (widget.onSwitchTab != null) {
                                  widget.onSwitchTab!(2);
                                } else {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const TradeScreen(initialIsBuy: false)),
                                  );
                                }
                              },
                            ),
                            SizedBox(width: quickActionGap),
                            _buildQuickActionBtn(
                              icon: Icons.swap_horiz_rounded,
                              color: AppColors.stockPurple,
                              bg: AppColors.stockPurpleBg,
                              label: 'Negotiate',
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const NegotiationScreen()),
                                );
                              },
                            ),
                            SizedBox(width: quickActionGap),
                            _buildQuickActionBtn(
                              icon: Icons.account_balance_outlined,
                              color: AppColors.primaryBlue,
                              bg: AppColors.metricCardBgBlue,
                              label: 'Escrow',
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const EscrowScreen()),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        // 3. Pending Actions (Figma 2.1)
                        _buildSectionHeader(
                          title: 'Pending Actions',
                          actionLabel: data.pendingActions.isNotEmpty
                              ? 'View All (${data.pendingActionsCount})'
                              : null,
                          onAction: data.pendingActions.isNotEmpty ? _openPendingActions : null,
                        ),
                        const SizedBox(height: 10),

                        if (_dashboardData == null && data.pendingActions.isEmpty)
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
                                'Loading Pending Actions data...',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                        else if (data.pendingActions.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                            ),
                            child: const Center(
                              child: Text(
                                'No pending actions required',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                        else
                          ...data.pendingActions.map((action) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: _buildPendingActionTile(
                              icon: action.resolvedIcon,
                              iconColor: action.resolvedIconColor,
                              iconBg: action.resolvedIconBg,
                              title: action.title,
                              subtitle: action.subtitle,
                              urgency: action.urgency,
                              urgencyColor: action.resolvedUrgencyColor,
                              actionText: action.actionText,
                              onTap: () => _handlePendingActionRoute(action),
                            ),
                          )),
                        const SizedBox(height: 16),

                        // 4. Group Market Snapshot (Figma 2.1)
                        _buildSectionHeader(
                          title: 'Group Companies',
                          actionLabel: 'All Companies →',
                          onAction: _openGroupCompanies,
                        ),
                        const SizedBox(height: 10),

                        if (_dashboardData == null && marketStocks.isEmpty)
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
                                'Loading group market data...',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                        else
                          ...marketStocks.take(3).map((stock) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: InkWell(
                              onTap: () => _openStockDetails(stock),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: stock.iconBgColor,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(stock.icon, color: stock.iconColor, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            stock.name,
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
                                            '${stock.symbol} · Vol: ${stock.volume}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '₹${stock.price.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.navyText,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${stock.isGainer ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: stock.isGainer ? AppColors.stockGreen : AppColors.stockRed,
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
                        const SizedBox(height: 14),

                        // 5. My Holdings (Figma 2.1)
                        _buildSectionHeader(
                          title: 'My Holdings',
                          actionLabel: data.topHoldings.isNotEmpty ? 'View All →' : null,
                          onAction: data.topHoldings.isNotEmpty ? _openMyHoldings : null,
                        ),
                        const SizedBox(height: 10),

                        if (data.topHoldings.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'No active shareholdings yet. Buy shares on the Internal Market to track performance.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                InkWell(
                                  onTap: () => widget.onSwitchTab?.call(1),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryBlue.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
                                    ),
                                    child: const Text(
                                      'Browse Market →',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Row(
                            children: [
                              _buildHoldingSummaryCard(
                                symbol: data.topHoldings[0].symbol,
                                shares: data.topHoldings[0].shares,
                                value: data.topHoldings[0].value,
                                pct: data.topHoldings[0].pct,
                                isPositive: data.topHoldings[0].isPositive,
                                stock: data.topHoldings[0].toStock,
                              ),
                              if (data.topHoldings.length > 1) ...[
                                SizedBox(width: holdingCardGap),
                                _buildHoldingSummaryCard(
                                  symbol: data.topHoldings[1].symbol,
                                  shares: data.topHoldings[1].shares,
                                  value: data.topHoldings[1].value,
                                  pct: data.topHoldings[1].pct,
                                  isPositive: data.topHoldings[1].isPositive,
                                  stock: data.topHoldings[1].toStock,
                                ),
                              ],
                            ],
                          ),
                        const SizedBox(height: 24),

                        // 6. Trade History (from Portfolio)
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
                                  const Text('Trade History', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                                  if ((_tradeHistoryCount ?? _tradeHistoryOrders.length) > 0)
                                    GestureDetector(
                                      onTap: _openTradeHistoryScreen,
                                      child: Text(
                                        'View All (${_tradeHistoryCount ?? _tradeHistoryOrders.length}) →',
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (_tradeHistoryOrders.isEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  alignment: Alignment.center,
                                  child: const Text(
                                    'No recent trades executed yet.',
                                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                )
                              else
                                ..._tradeHistoryOrders.take(2).map((trade) {
                                  final isBuy = trade.orderSide.toUpperCase() == 'BUY';
                                  return InkWell(
                                    onTap: _openTradeHistoryScreen,
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: AppColors.borderSubtle),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: isBuy ? AppColors.greenLightTint : AppColors.redLightSurface,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              trade.orderSide.toUpperCase(),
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
                                                Text(trade.symbol, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.navyText)),
                                                const SizedBox(height: 1),
                                                Text('${trade.quantity} sh @ ₹${trade.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                                              ],
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text(trade.formattedValue, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.navyText)),
                                              const SizedBox(height: 1),
                                              Text(trade.placedAt, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ),
              ),
            );

    if (widget.onSwitchTab != null) {
      return scrollableBody;
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    10.0,
                    horizontalPadding,
                    6.0,
                  ),
                  child: AppHeaderBar(
                    onSwitchTab: widget.onSwitchTab,
                    onOpenNotifications: _openNotifications,
                    onOpenProfile: _openProfile,
                  ),
                ),
              ),
            ),
            Expanded(child: scrollableBody),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
    );
  },
);
      },
    );
  }

  // --- Helper Widgets ---

  Widget _buildHeroSubMetric(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 0.3,
              ),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionBtn({
    required IconData icon,
    required Color color,
    required Color bg,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navyText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
        if (actionLabel != null && onAction != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryBlue,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPendingActionTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required String urgency,
    required Color urgencyColor,
    required String actionText,
    required VoidCallback onTap,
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
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navyText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: urgencyColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        urgency,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          color: urgencyColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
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
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionText,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHoldingSummaryCard({
    required String symbol,
    required String shares,
    required String value,
    required String pct,
    required bool isPositive,
    required Stock stock,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () => _openStockDetails(stock),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    symbol,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: AppColors.greenLightTint,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      pct,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.stockGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navyText,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  shares,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
