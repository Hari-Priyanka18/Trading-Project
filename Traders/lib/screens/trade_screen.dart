import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../services/mobile_market_api_service.dart';
import '../services/mobile_trade_api_service.dart';
import '../widgets/app_header_bar.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/charts/trade_terminal_chart.dart';
import 'order_confirmation_screen.dart';
import 'my_orders_screen.dart';

class TradeScreen extends StatefulWidget {
  final Stock? preselectedStock;
  final bool initialIsBuy;
  final ValueChanged<int>? onSwitchTab;
  final ScrollController? scrollController;
  final Listenable? chartResetListenable;

  const TradeScreen({
    super.key,
    this.preselectedStock,
    this.initialIsBuy = true,
    this.onSwitchTab,
    this.scrollController,
    this.chartResetListenable,
  });

  @override
  State<TradeScreen> createState() => _TradeScreenState();
}

class _TradeScreenState extends State<TradeScreen> {
  late bool _isBuy;
  late Stock _selectedStock;
  List<Stock> _availableStocks = [];
  String _orderType = 'Limit'; // 'Limit', 'Market', 'Stop Loss'
  int _quantity = 50;
  late TextEditingController _qtyController;
  late TextEditingController _priceController;

  double _availableFunds = 0.0;
  int _availableShares = 0;
  int _lockedShares = 0;
  double _avgCost = 0.0;
  bool _isLoadingHoldings = true;

  @override
  void initState() {
    super.initState();
    _isBuy = widget.initialIsBuy;
    _selectedStock = widget.preselectedStock ?? Stock.empty();
    _qtyController = TextEditingController(text: _quantity.toString());
    _priceController = TextEditingController(
      text: _selectedStock.price > 0 ? _selectedStock.price.toStringAsFixed(2) : '',
    );
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final compResp = await MobileMarketApiService.instance.getCompanies();
      if (!mounted) return;
      if (compResp.success && compResp.data != null && compResp.data!.isNotEmpty) {
        final loaded = compResp.data!;
        Stock current;
        if (widget.preselectedStock != null) {
          current = loaded.firstWhere(
            (s) =>
                s.symbol.toUpperCase() == widget.preselectedStock!.symbol.toUpperCase() ||
                s.shortCode.toUpperCase() == widget.preselectedStock!.shortCode.toUpperCase(),
            orElse: () => widget.preselectedStock!,
          );
        } else {
          current = loaded.first;
        }

        setState(() {
          _availableStocks = loaded;
          _selectedStock = current;
          _priceController.text = current.price.toStringAsFixed(2);
        });
      }

      if (_selectedStock.symbol.trim().isNotEmpty) {
        await _fetchTerminalData(_selectedStock.symbol);
      } else if (mounted) {
        setState(() => _isLoadingHoldings = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingHoldings = false);
    }
  }

  Future<void> _fetchTerminalData(String symbol) async {
    setState(() {
      _isLoadingHoldings = true;
    });
    try {
      final termFut = MobileTradeApiService.instance.getTerminal(symbol);
      final sellFut = MobileTradeApiService.instance.getSellForm(symbol);
      await Future.wait([termFut, sellFut]);
      if (!mounted) return;
      final termResp = await termFut;
      final sellResp = await sellFut;

      setState(() {
        if (termResp.success && termResp.data != null) {
          _availableFunds = termResp.data!.availableCash;
          _availableShares = termResp.data!.availableShares;
        }
        if (sellResp.success && sellResp.data != null) {
          _availableShares = sellResp.data!.sharesAvailable;
          _lockedShares = sellResp.data!.sharesLocked;
          _avgCost = sellResp.data!.avgCostPrice;
        }
        _isLoadingHoldings = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoadingHoldings = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _onStockChanged(Stock? newStock) {
    if (newStock == null) return;
    setState(() {
      _selectedStock = newStock;
      _priceController.text = newStock.price.toStringAsFixed(2);
      _availableShares = 0;
      _lockedShares = 0;
      _avgCost = 0.0;
    });
    _fetchTerminalData(newStock.symbol);
  }

  void _adjustQuantity(int delta) {
    final current = int.tryParse(_qtyController.text) ?? 0;
    final next = (current + delta).clamp(1, 50000);
    setState(() {
      _quantity = next;
      _qtyController.text = next.toString();
    });
  }

  void _onOrderTypeChanged(String type) {
    setState(() {
      _orderType = type;
      if (type == 'Market') {
        _priceController.text = _selectedStock.price.toStringAsFixed(2);
      }
    });
  }

  void _useMarketPrice() {
    setState(() {
      _priceController.text = _selectedStock.price.toStringAsFixed(2);
    });
  }

  void _onProceedToReview() {
    final price = double.tryParse(_priceController.text) ?? _selectedStock.price;
    final qty = int.tryParse(_qtyController.text) ?? _quantity;

    if (!_isBuy) {
      if (_isLoadingHoldings) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Checking available shares, please wait...'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      if (_availableShares <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No shares available to sell (Available: 0 shares).'),
            backgroundColor: AppColors.stockRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      if (qty <= 0 || qty > _availableShares) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Insufficient shares. Only $_availableShares shares available to sell.'),
            backgroundColor: AppColors.stockRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderConfirmationScreen(
          stock: _selectedStock,
          isBuy: _isBuy,
          quantity: qty,
          price: price,
          orderType: _orderType,
          availableFunds: _availableFunds,
        ),
      ),
    );
  }

  void _openMyOrders() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Guaranteed unique stock map containing _selectedStock exactly once
    final Map<String, Stock> uniqueMap = {};
    for (final s in _availableStocks) {
      final symKey = s.symbol.trim().toUpperCase();
      if (symKey.isNotEmpty) {
        uniqueMap[symKey] = s;
      }
    }
    final selKey = _selectedStock.symbol.trim().toUpperCase();
    if (!uniqueMap.containsKey(selKey)) {
      uniqueMap[selKey] = _selectedStock;
    }
    final dropdownStocks = uniqueMap.values.toList();
    final effectiveStock = uniqueMap[selKey] ?? dropdownStocks.first;

    final themeColor = _isBuy ? AppColors.stockGreen : AppColors.stockRed;
    final double parsedPrice = double.tryParse(_priceController.text) ?? effectiveStock.price;
    final double orderTotal = _quantity * parsedPrice;
    final double pnlOnSale = (_quantity * (parsedPrice - _avgCost));
    final double pnlOnSalePct = _avgCost > 0 ? (pnlOnSale / (_quantity * _avgCost)) * 100 : 0.0;

    final scrollableBody = SingleChildScrollView(
      controller: widget.scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title Row: Trade Terminal + Wallet Badge + My Orders Button
          Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Trade Terminal',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navyText,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Instant Execution · Internal Order Book',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Wallet Funds Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.metricCardBgBlue,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.account_balance_wallet_outlined, size: 14, color: AppColors.primaryBlue),
                            const SizedBox(width: 4),
                            Text(
                              '₹${(_availableFunds / 100000).toStringAsFixed(2)} L',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),

                      // My Orders Button with Badge
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.receipt_long_outlined, color: AppColors.navyText),
                            tooltip: 'My Orders',
                            onPressed: _openMyOrders,
                          ),
                          Positioned(
                            top: 10,
                            right: 8,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryBlue,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 1. Stock Selector Dropdown (Figma 4.1)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: effectiveStock.symbol,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primaryBlue),
                  items: dropdownStocks.map((stock) {
                    return DropdownMenuItem<String>(
                      value: stock.symbol,
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: stock.iconBgColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(stock.icon, color: stock.iconColor, size: 16),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              stock.symbol.isEmpty
                                  ? 'Select Company'
                                  : '${stock.symbol} — ${stock.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navyText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '₹${stock.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyText,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newSymbol) {
                    if (newSymbol == null) return;
                    final match = dropdownStocks.firstWhere(
                      (s) => s.symbol.trim().toUpperCase() == newSymbol.trim().toUpperCase(),
                      orElse: () => _selectedStock,
                    );
                    _onStockChanged(match);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 2. Stock Hero Header Card (Price, Change, High/Low) (Figma 4.1)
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              effectiveStock.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '₹${effectiveStock.price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.navyText,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: effectiveStock.isGainer ? AppColors.greenLightTint : AppColors.redLightSurface,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${effectiveStock.isGainer ? '+' : ''}${effectiveStock.changePercent.toStringAsFixed(2)}%',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: effectiveStock.isGainer ? AppColors.stockGreen : AppColors.stockRed,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('H: ₹${effectiveStock.dayHigh.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, color: AppColors.stockGreen, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text('L: ₹${effectiveStock.dayLow.toStringAsFixed(2)}', style: const TextStyle(fontSize: 11, color: AppColors.stockRed, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Stock Graph / Chart
            TradeTerminalChart(
              stock: effectiveStock,
              chartResetListenable: widget.chartResetListenable,
            ),
            const SizedBox(height: 16),

            // 3. Segmented Buy / Sell Toggle Buttons (Figma 4.1)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.metricCardBgBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _isBuy = true),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isBuy ? AppColors.stockGreen : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _isBuy
                              ? [BoxShadow(color: AppColors.stockGreen.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 2))]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Buy ${effectiveStock.symbol}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: _isBuy ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _isBuy = false),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isBuy ? AppColors.stockRed : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: !_isBuy
                              ? [BoxShadow(color: AppColors.stockRed.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 2))]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Sell ${effectiveStock.symbol}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: !_isBuy ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Sell Context: Holdings Info Box (Figma 4.3)
            if (!_isBuy) ...[
              Row(
                children: [
                  _buildMiniContextBox(
                    'Available',
                    '$_availableShares shares',
                    _availableShares <= 0 ? AppColors.stockRed : AppColors.navyText,
                  ),
                  const SizedBox(width: 8),
                  _buildMiniContextBox('🔒 Locked', '$_lockedShares shares', AppColors.deepAmber),
                  const SizedBox(width: 8),
                  _buildMiniContextBox('Avg Cost', '₹${_avgCost.toStringAsFixed(0)}', AppColors.stockGreen),
                ],
              ),
              if (!_isLoadingHoldings && _availableShares <= 0) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.redLightSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.redBorderSubtle),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 18, color: AppColors.stockRed),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'No shares available to sell. Available: 0 shares.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.stockRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (!_isLoadingHoldings && _quantity > _availableShares) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.redLightSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.redBorderSubtle),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.stockRed),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Insufficient shares. Available: $_availableShares shares.',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.stockRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
            ] else ...[
              // Buy Context: Available Funds Banner (Figma 4.2)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.metricCardBgBlue,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.softBlueChipBg),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Available Funds:', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '₹${_availableFunds.toStringAsFixed(0)} (~${parsedPrice > 0 ? (_availableFunds / parsedPrice).floor() : 0} shares)',
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 5. Order Type Selector Chips (Figma 4.1)
            Row(
              children: ['Limit', 'Market', 'Stop Loss'].map((type) {
                final isSelected = _orderType == type;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3.0),
                    child: ChoiceChip(
                      label: Center(
                        child: Text(
                          type,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? Colors.white : AppColors.navyText,
                          ),
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.primaryBlue,
                      backgroundColor: Colors.white,
                      showCheckmark: false,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isSelected ? AppColors.primaryBlue : AppColors.borderSubtle,
                        ),
                      ),
                      onSelected: (_) => _onOrderTypeChanged(type),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // 6. Quantity Stepper Control (Figma 4.1)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'QUANTITY (SHARES)',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildStepperBtn(Icons.remove, () => _adjustQuantity(-10)),
                      const SizedBox(width: 8),
                      _buildStepperBtn(Icons.remove_circle_outline, () => _adjustQuantity(-1)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _qtyController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navyText,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          onChanged: (val) {
                            final parsed = int.tryParse(val) ?? 1;
                            setState(() => _quantity = parsed);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      _buildStepperBtn(Icons.add_circle_outline, () => _adjustQuantity(1)),
                      const SizedBox(width: 8),
                      _buildStepperBtn(Icons.add, () => _adjustQuantity(10)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 7. Limit Price Input (Figma 4.1)
            Container(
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
                        '${_orderType.toUpperCase()} PRICE (₹)',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      GestureDetector(
                        onTap: _useMarketPrice,
                        child: const Text(
                          'Use Market Price',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    enabled: _orderType != 'Market',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navyText,
                    ),
                    decoration: InputDecoration(
                      prefixText: '₹ ',
                      prefixStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.borderSubtle),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 8. Order Summary Card (Figma 4.2 & 4.3)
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
                    'Order Summary',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSummaryRow('Quantity', '$_quantity shares'),
                  _buildSummaryRow('Price per Share', '₹${parsedPrice.toStringAsFixed(2)}'),
                  if (!_isBuy) ...[
                    _buildSummaryRow('Gross Proceeds', '₹${orderTotal.toStringAsFixed(2)}'),
                    _buildSummaryRow(
                      'P&L on Sale',
                      '${pnlOnSale >= 0 ? '+' : ''}₹${pnlOnSale.toStringAsFixed(2)} (${pnlOnSalePct.toStringAsFixed(1)}%)',
                      valueColor: pnlOnSale >= 0 ? AppColors.stockGreen : AppColors.stockRed,
                    ),
                  ],
                  _buildSummaryRow('Settlement', 'T+2 Internal Cycle'),
                  const Divider(height: 16, color: AppColors.divider),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isBuy ? 'Total to Pay' : 'Net Proceeds',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                      ),
                      Text(
                        '₹${orderTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: _isBuy ? AppColors.navyText : AppColors.stockGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 9. Primary Action CTA Button (Figma 4.1)
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 50),
              child: ElevatedButton(
                onPressed: (!_isBuy &&
                        (_isLoadingHoldings ||
                            _availableShares <= 0 ||
                            _quantity <= 0 ||
                            _quantity > _availableShares))
                    ? null
                    : _onProceedToReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: themeColor.withValues(alpha: 0.55),
                  disabledForegroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  _isBuy ? 'Review Buy Order →' : 'Review Sell Order →',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 30),
        ],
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
          ? const AppBottomNavBar(currentIndex: 2)
          : null,
    );
  }

  Widget _buildStepperBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.grayLightBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: AppColors.navyText),
      ),
    );
  }

  Widget _buildMiniContextBox(String label, String value, Color valueColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: valueColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.navyText,
            ),
          ),
        ],
      ),
    );
  }
}
