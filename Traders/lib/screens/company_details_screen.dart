import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../services/mobile_market_api_service.dart';
import '../widgets/charts/interactive_stock_chart.dart';
import '../widgets/trading/order_book_widget.dart';
import '../widgets/trading/fundamentals_widget.dart';
import 'trade_screen.dart';
import 'market_chart_screen.dart';

class CompanyDetailsScreen extends StatefulWidget {
  final Stock stock;

  const CompanyDetailsScreen({
    super.key,
    required this.stock,
  });

  @override
  State<CompanyDetailsScreen> createState() => _CompanyDetailsScreenState();
}

class _CompanyDetailsScreenState extends State<CompanyDetailsScreen> {
  // 0: Overview, 1: Order Book, 2: Recent Trades, 3: Fundamentals, 4: Documents
  int _activeTab = 0;
  late Stock _stock;
  bool _isLoading = true;
  late List<double> _currentDataPoints;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _stock = widget.stock;
    _currentDataPoints = widget.stock.pricePoints1D;
    _fetchLiveDetails();
  }

  Future<void> _fetchLiveDetails() async {
    final response = await MobileMarketApiService.instance.getCompanyDetails(_stock.symbol);
    if (!mounted) return;
    if (response.isSuccess && response.data != null) {
      setState(() {
        _stock = response.data!;
        _isLoading = false;
        _currentDataPoints = _stock.pricePoints1D.isNotEmpty ? _stock.pricePoints1D : [_stock.price];
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onTimeframeSelected(String timeframe) {
    setState(() {
      if (timeframe == '1D') {
        _currentDataPoints = _stock.pricePoints1D;
      } else if (timeframe == '1W') {
        _currentDataPoints = _stock.pricePoints1W;
      } else if (timeframe == '1M') {
        _currentDataPoints = _stock.pricePoints1M;
      } else {
        _currentDataPoints = _stock.pricePoints1Y;
      }
    });
  }

  void _openTradeScreen({required bool isBuy}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TradeScreen(
          preselectedStock: _stock,
          initialIsBuy: isBuy,
        ),
      ),
    );
  }

  void _switchToTab(int tabIndex) {
    setState(() {
      _activeTab = tabIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stock = _stock;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navyText),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              stock.symbol,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.navyText,
              ),
            ),
            Text(
              stock.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          // Chart shortcut button (Figma 3.4)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => MarketChartScreen(initialStock: stock),
                  ),
                );
              },
              icon: const Icon(Icons.show_chart, size: 14, color: AppColors.primaryBlue),
              label: const Text(
                'Chart',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.borderBlueAccent),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                backgroundColor: Colors.white,
              ),
            ),
          ),
          // Docs shortcut button (Figma 3.3)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: OutlinedButton.icon(
              onPressed: () => _switchToTab(4),
              icon: const Icon(Icons.description_outlined, size: 14, color: AppColors.primaryBlue),
              label: const Text(
                'Docs',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryBlue,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.borderBlueAccent),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                backgroundColor: _activeTab == 4 ? AppColors.metricCardBgBlue : Colors.white,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_border, color: AppColors.navyText),
            tooltip: 'Add to Watchlist',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${stock.symbol} added to Watchlist'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.navyText),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Sharing ${stock.name} (${stock.symbol}) link...'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: LinearProgressIndicator(color: AppColors.primaryBlue, minHeight: 2),
              ),

            // Top Stock Header info (Figma 3.3)
            _buildStockHeroHeader(stock),
            const SizedBox(height: 16),

            // Interactive Stock Chart with Timeframe Selector (Figma 3.4)
            InteractiveStockChart(
              dataPoints: _currentDataPoints,
              isPositive: stock.isGainer,
              currentPrice: stock.price,
              change: stock.change,
              changePercent: stock.changePercent,
              onTimeframeChanged: _onTimeframeSelected,
            ),
            const SizedBox(height: 16),

            // 5-Sub-Navigation Tab Selector (Figma 3.3 - 3.8)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildTabChip(0, 'Overview', Icons.dashboard_outlined),
                  _buildTabChip(1, 'Order Book', Icons.menu_book_outlined),
                  _buildTabChip(2, 'Recent Trades', Icons.swap_horiz_rounded),
                  _buildTabChip(3, 'Fundamentals', Icons.analytics_outlined),
                  _buildTabChip(4, 'Documents', Icons.folder_open_outlined),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tab View Contents
            if (_activeTab == 0) ...[
              // Figma 3.3 Overview Tab
              _buildOverviewTab(stock),
            ] else if (_activeTab == 1) ...[
              // Figma 3.5 Dedicated Order Book Tab
              _buildOrderBookTab(stock),
            ] else if (_activeTab == 2) ...[
              // Figma 3.6 Dedicated Recent Trades Tab
              _buildRecentTradesTab(stock),
            ] else if (_activeTab == 3) ...[
              // Figma 3.7 Dedicated Fundamentals Tab
              _buildFundamentalsTab(stock),
            ] else if (_activeTab == 4) ...[
              // Figma 3.8 Dedicated Company Documents Tab
              _buildDocumentsTab(stock),
            ],

            const SizedBox(height: 80), // Padding for sticky bottom buy/sell
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _openTradeScreen(isBuy: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.stockGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'BUY SHARES',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _openTradeScreen(isBuy: false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.stockRed,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'SELL SHARES',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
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

  // --- Top Hero Header (Stock Name, Big Price, Change Pill, Day OHLC) ---
  Widget _buildStockHeroHeader(Stock stock) {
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
              Expanded(
                child: Text(
                  stock.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.metricCardBgBlue,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  stock.sector,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '₹${stock.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: stock.isGainer ? AppColors.greenLightTint : AppColors.redLightSurface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      stock.isGainer ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                      size: 16,
                      color: stock.isGainer ? AppColors.stockGreen : AppColors.stockRed,
                    ),
                    Text(
                      '${stock.isGainer ? '+' : ''}₹${stock.change.abs().toStringAsFixed(2)} (${stock.changePercent.abs().toStringAsFixed(2)}%)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: stock.isGainer ? AppColors.stockGreen : AppColors.stockRed,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 10),
          // Day High, Low, Open metrics
          Row(
            children: [
              _buildMiniMetric('High', '₹${stock.dayHigh.toStringAsFixed(2)}', AppColors.stockGreen),
              _buildMiniMetric('Low', '₹${stock.dayLow.toStringAsFixed(2)}', AppColors.stockRed),
              _buildMiniMetric('Open', '₹${stock.dayOpen.toStringAsFixed(2)}', AppColors.navyText),
              _buildMiniMetric('52W H', '₹${stock.high52.toStringAsFixed(2)}', AppColors.textSecondary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniMetric(String label, String value, Color valueColor) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabChip(int index, String label, IconData icon) {
    final isSelected = _activeTab == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        avatar: Icon(
          icon,
          size: 15,
          color: isSelected ? Colors.white : AppColors.textSecondary,
        ),
        label: Text(label),
        selected: isSelected,
        selectedColor: AppColors.primaryBlue,
        backgroundColor: Colors.white,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppColors.navyText,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? AppColors.primaryBlue : AppColors.borderSubtitle,
          ),
        ),
        onSelected: (_) => _switchToTab(index),
      ),
    );
  }

  // ===========================================================================
  // TAB 0: OVERVIEW (Figma 3.3)
  // ===========================================================================
  Widget _buildOverviewTab(Stock stock) {
    final myShares = 850;
    final myValue = (myShares * stock.price);
    final myReturnPct = 14.82;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. My Position Card (Figma 3.3)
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
                  const Text(
                    'My Position',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.greenLightTint,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '+$myReturnPct%',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.stockGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Shares Held',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$myShares',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navyText,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Current Value',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${(myValue / 100000).toStringAsFixed(2)} L',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.stockGreen,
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

        // 2. Market Info Card (Figma 3.3)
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
              const Text(
                'Market Info',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 10),
              _buildKeyValueRow('Market Cap', '₹${stock.marketCapCr} Cr'),
              _buildKeyValueRow('52W High', '₹${stock.high52.toStringAsFixed(2)}'),
              _buildKeyValueRow('52W Low', '₹${stock.low52.toStringAsFixed(2)}'),
              _buildKeyValueRow('Dividend Yield', '${stock.dividendYield}%'),
              _buildKeyValueRow('P/E Ratio', '${stock.peRatio}x'),
              _buildKeyValueRow('EPS (TTM)', '₹${stock.eps.toStringAsFixed(2)}'),
              _buildKeyValueRow(
                'Today\'s Volume',
                '${stock.volume.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} shares',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Open Orders Preview (Figma 3.3)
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
                  const Text(
                    'Active Open Orders',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _switchToTab(1),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50, 24),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Order Book →',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildOpenOrderItem('BUY', 50, (stock.price * 0.995), 'Open'),
              const Divider(height: 12, color: AppColors.divider),
              _buildOpenOrderItem('SELL', 100, (stock.price * 1.015), 'Open'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4. About the Company Card
        _buildCompanyInformationCard(stock),
      ],
    );
  }

  Widget _buildOpenOrderItem(String side, int qty, double price, String status) {
    final isBuy = side == 'BUY';
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: isBuy ? AppColors.greenLightTint : AppColors.redLightSurface,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            side,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: isBuy ? AppColors.stockGreen : AppColors.stockRed,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '$qty @ ₹${price.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.navyText,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.metricCardBgBlue,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            status.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryBlue,
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // TAB 1: ORDER BOOK (Figma 3.5)
  // ===========================================================================
  Widget _buildOrderBookTab(Stock stock) {
    final spreadAmount = 4.50;
    final spreadPct = ((spreadAmount / stock.price) * 100).toStringAsFixed(2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Figma 3.5 Spread Card
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            children: [
              const Text(
                'Market Spread & Mid Price',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '₹${stock.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.amberLightSurface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.stockAmberBorder),
                ),
                child: Text(
                  'Spread: ₹${spreadAmount.toStringAsFixed(2)} ($spreadPct%)',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepAmber,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Dedicated Order Book Widget (full depth)
        OrderBookWidget(
          bids: stock.bids,
          asks: stock.asks,
          currentPrice: stock.price,
          compact: false,
        ),
        const SizedBox(height: 16),

        // Internal Matching Engine Info Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.metricCardBgBlue,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderBlueLight),
          ),
          child: Row(
            children: const [
              Icon(Icons.bolt, color: AppColors.primaryBlue, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Matched internally via Atirath High-Frequency Internal Matching Engine (IME) with instant execution & 0% brokerage.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.navyText,
                    height: 1.35,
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
  // TAB 2: RECENT TRADES (Figma 3.6)
  // ===========================================================================
  Widget _buildRecentTradesTab(Stock stock) {
    final trades = stock.recentTrades;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.stockGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Live Execution Tape',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.metricCardBgBlue,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'IME Live Feed',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.all(Radius.circular(6)),
            ),
            child: Row(
              children: const [
                Expanded(
                  flex: 3,
                  child: Text(
                    'TIME',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      'TYPE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'PRICE (₹)',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'QTY',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Recent Trades List
          if (trades.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              alignment: Alignment.center,
              child: const Text(
                'No recent trades recorded for this stock yet.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            ...trades.map((trade) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.grayLightBg, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      trade.time,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontFamily: 'monospace',
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: trade.isBuy ? AppColors.greenLightTint : AppColors.redLightSurface,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          trade.isBuy ? 'BUY' : 'SELL',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: trade.isBuy ? AppColors.stockGreen : AppColors.stockRed,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      '₹${trade.price.toStringAsFixed(2)}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyText,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '${trade.quantity}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navyText,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 12),
          const Text(
            '• Trades are matched in real-time according to price-time priority.',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TAB 3: FUNDAMENTALS (Figma 3.7)
  // ===========================================================================
  Widget _buildFundamentalsTab(Stock stock) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Fundamentals Widget (Standard Key Metrics & 52-week position)
        FundamentalsWidget(stock: stock),
        const SizedBox(height: 16),

        // 2. Financial Performance (Figma 3.7)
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
              const Text(
                'Financial Performance',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 10),
              _buildKeyValueRow('Revenue (TTM)', '₹${(stock.marketCapCr * 0.42).toStringAsFixed(0)} Cr'),
              _buildKeyValueRow('Net Profit', '₹${(stock.marketCapCr * 0.11).toStringAsFixed(1)} Cr'),
              _buildKeyValueRow('EPS (TTM)', '₹${stock.eps.toStringAsFixed(2)}'),
              _buildKeyValueRow('P/E Ratio', '${stock.peRatio}x'),
              _buildKeyValueRow('Book Value', '₹${stock.bookValue.toStringAsFixed(2)}'),
              _buildKeyValueRow('Price/Book', '${(stock.price / stock.bookValue).toStringAsFixed(2)}x'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Dividend Details (Figma 3.7)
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
              const Text(
                'Dividend & Yields',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 10),
              _buildKeyValueRow('Dividend per Share', '₹${(stock.price * stock.dividendYield / 100).toStringAsFixed(2)}'),
              _buildKeyValueRow('Dividend Yield', '${stock.dividendYield}%'),
              _buildKeyValueRow('Ex-Dividend Date', 'Mar 15, 2026'),
              _buildKeyValueRow('Payout Ratio', '24.8%'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4. Shareholding Details (Figma 3.7)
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
              const Text(
                'Shareholding Pattern',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 12),
              ...stock.shareholding.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.category,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.navyText,
                            ),
                          ),
                          Text(
                            '${item.percentage.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: item.percentage / 100,
                          backgroundColor: AppColors.graySubtleBorder,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryBlue,
                          ),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 5. Profitability Ratios (Figma 3.7)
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
              const Text(
                'Profitability Ratios',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 10),
              _buildKeyValueRow('ROE', '${stock.roe}%', isHighlighted: true),
              _buildKeyValueRow('ROA', '9.2%', isHighlighted: true),
              _buildKeyValueRow('EBITDA Margin', '${stock.quarterlyFinancials.isNotEmpty ? stock.quarterlyFinancials.first.ebitdaMargin : 22.1}%', isHighlighted: true),
              _buildKeyValueRow('Debt / Equity', '${stock.debtToEquity}x'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 6. Quarterly Financials Table
        _buildQuarterlyFinancialsSection(stock),
      ],
    );
  }

  // ===========================================================================
  // TAB 4: DOCUMENTS (Figma 3.8)
  // ===========================================================================
  Widget _buildDocumentsTab(Stock stock) {
    final categories = stock.documentCategories;

    if (categories.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSubtle, width: 1.2),
        ),
        alignment: Alignment.center,
        child: Column(
          children: const [
            Icon(Icons.folder_open_rounded, size: 40, color: AppColors.neutralIcon),
            SizedBox(height: 8),
            Text(
              'No official documents filed yet for this company.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Category Loop
        ...categories.map((cat) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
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
                  Text(
                    cat.category,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...cat.items.map((doc) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.metricCardBgBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.picture_as_pdf_outlined,
                              color: AppColors.primaryBlue,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doc.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.navyText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${doc.size} · ${doc.date}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.download_rounded, color: AppColors.primaryBlue, size: 20),
                            tooltip: 'Download Document',
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Downloading ${doc.title}...'),
                                  duration: const Duration(seconds: 2),
                                  action: SnackBarAction(
                                    label: 'VIEW',
                                    textColor: Colors.amber,
                                    onPressed: () {},
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // --- Helper Widgets ---
  Widget _buildKeyValueRow(String label, String value, {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          if (isHighlighted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
              decoration: BoxDecoration(
                color: AppColors.greenLightTint,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.stockGreen,
                ),
              ),
            )
          else
            Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.navyText,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCompanyInformationCard(Stock stock) {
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
          const Text(
            'About the Company',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.navyText,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            stock.description,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.business, 'Sector / Industry', stock.sector),
          _buildInfoRow(Icons.person_outline, 'Managing Director / CEO', stock.ceo),
          _buildInfoRow(Icons.calendar_today_outlined, 'Incorporation Year', '${stock.incorporatedYear}'),
          _buildInfoRow(Icons.location_on_outlined, 'Headquarters', stock.headOffice),
        ],
      ),
    );
  }

  Widget _buildQuarterlyFinancialsSection(Stock stock) {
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
          const Text(
            'Quarterly Financial Performance',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.navyText,
            ),
          ),
          const SizedBox(height: 12),
          Table(
            border: const TableBorder(
              horizontalInside: BorderSide(
                color: AppColors.divider,
                width: 1,
              ),
            ),
            children: [
              TableRow(
                decoration: const BoxDecoration(color: AppColors.surface),
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Text('Quarter', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Text('Revenue (Cr)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Text('Net Profit', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Text('EBITDA %', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  ),
                ],
              ),
              ...stock.quarterlyFinancials.map(
                (q) => TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      child: Text(q.quarter, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.navyText)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      child: Text('₹${q.revenueCr}', style: const TextStyle(fontSize: 11.5, color: AppColors.navyText)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      child: Text('₹${q.netProfitCr}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.stockGreen)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      child: Text('${q.ebitdaMargin}%', style: const TextStyle(fontSize: 11.5, color: AppColors.navyText)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: AppColors.textGrayDark),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navyText,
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
