import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/mobile_transaction_models.dart';
import '../services/mobile_transaction_api_service.dart';

class RecentTransactionsScreen extends StatefulWidget {
  const RecentTransactionsScreen({super.key});

  @override
  State<RecentTransactionsScreen> createState() => _RecentTransactionsScreenState();
}

class _RecentTransactionsScreenState extends State<RecentTransactionsScreen> {
  int _activeFilterIndex = 0;
  final List<String> _filters = ['All', 'Buy', 'Sell', 'Settlement', 'Transfer'];

  List<MobileTransactionModel> _transactions = [];
  bool _isLoading = true;
  int _loadToken = 0;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final int token = ++_loadToken;
    setState(() => _isLoading = true);
    final filter = _filters[_activeFilterIndex];
    try {
      final resp = await MobileTransactionApiService.instance.getMobileTransactions(
        filter: filter == 'All' ? null : filter.toLowerCase(),
      );
      if (!mounted || token != _loadToken) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _transactions = _filterTransactions(resp.data!.transactions, filter);
          _isLoading = false;
        });
      } else {
        setState(() {
          _transactions = [];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted && token == _loadToken) {
        setState(() {
          _transactions = [];
          _isLoading = false;
        });
      }
    }
  }

  List<MobileTransactionModel> _filterTransactions(
    List<MobileTransactionModel> items,
    String filter,
  ) {
    final selected = filter.trim().toLowerCase();
    if (selected.isEmpty || selected == 'all') {
      return items;
    }
    return items.where((item) => _matchesFilter(item, selected)).toList();
  }

  bool _matchesFilter(MobileTransactionModel item, String selectedFilter) {
    final type = item.type.trim().toLowerCase();
    switch (selectedFilter) {
      case 'buy':
        return type == 'buy' || type.startsWith('buy');
      case 'sell':
        return type == 'sell' || type.startsWith('sell');
      case 'settlement':
        return type == 'settlement' ||
            type == 'settled' ||
            type.contains('settl');
      case 'transfer':
        return type == 'transfer' ||
            type == 'transferred' ||
            type.contains('transfer');
      default:
        return type == selectedFilter;
    }
  }

  void _onFilterSelected(int idx) {
    if (_activeFilterIndex != idx) {
      setState(() {
        _activeFilterIndex = idx;
      });
      _loadTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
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
          'Transactions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Tabs (Figma 2.4)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _filters.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final label = entry.value;
                  final isSelected = _activeFilterIndex == idx;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: isSelected,
                      selectedColor: AppColors.primaryBlue,
                      backgroundColor: AppColors.grayLightBg,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? AppColors.primaryBlue : Colors.transparent,
                        ),
                      ),
                      onSelected: (_) => _onFilterSelected(idx),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.borderSubtle),

          // Transactions List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primaryBlue),
                  )
                : _transactions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.receipt_long_outlined, size: 48, color: AppColors.slateGray400),
                            const SizedBox(height: 12),
                            Text(
                              _activeFilterIndex == 0
                                  ? 'No recent transactions found'
                                  : 'No ${_filters[_activeFilterIndex].toLowerCase()} transactions found',
                              style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.primaryBlue,
                        onRefresh: _loadTransactions,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          itemCount: _transactions.length,
                          itemBuilder: (context, index) {
                            final item = _transactions[index];
                            final type = item.type.trim().toLowerCase();
                            final isBuy = type == 'buy' || (type.isEmpty && item.isBuy);
                            final isSell = type == 'sell' || (type.isEmpty && !item.isBuy);
                            final isSettled = item.status == 'settled' || item.status == 'completed';

                            Color iconColor = isBuy
                                ? AppColors.stockGreen
                                : (isSell ? AppColors.stockRed : AppColors.primaryBlue);
                            Color iconBg = isBuy
                                ? AppColors.greenLightTint
                                : (isSell ? AppColors.redLightSurface : AppColors.metricCardBgBlue);
                            IconData iconData = isBuy
                                ? Icons.arrow_upward_rounded
                                : (isSell ? Icons.arrow_downward_rounded : Icons.swap_horiz_rounded);

                            final formattedType = type.isNotEmpty
                                ? '${type[0].toUpperCase()}${type.substring(1)} '
                                : 'Trade ';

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
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: iconBg,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(iconData, color: iconColor, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              formattedType,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.navyText,
                                              ),
                                            ),
                                            Flexible(
                                              child: Text(
                                                item.company,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.primaryBlue,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${item.id} · ${item.shares} shares @ ₹${item.price.toStringAsFixed(2)}',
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
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        item.formattedTotal.isNotEmpty
                                            ? item.formattedTotal
                                            : '₹${item.total.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.navyText,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            item.date,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                            decoration: BoxDecoration(
                                              color: isSettled ? AppColors.greenLightTint : AppColors.amberLightSurface,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              item.status.toUpperCase(),
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w700,
                                                color: isSettled ? AppColors.stockGreen : AppColors.deepAmber,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
