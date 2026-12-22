import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../services/mobile_transaction_api_service.dart';

/// Screen 7.9: Transaction Statement (Figma Reference: 07 — Portfolio / 7.9 Transaction Statement)
class TransactionStatementScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const TransactionStatementScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<TransactionStatementScreen> createState() => _TransactionStatementScreenState();
}

class _TransactionStatementScreenState extends State<TransactionStatementScreen> {
  String _selectedDuration = 'Last 30 Days';
  final List<String> _durations = ['Last 30 Days', 'Last 3 Months', 'FY 2026-27'];

  String _selectedType = 'All Types';
  final List<String> _typeFilters = ['All Types', 'Buy', 'Sell', 'Transfer', 'Settlement'];

  List<Map<String, dynamic>> _allTransactions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    try {
      final resp = await MobileTransactionApiService.instance.getMobileTransactions();
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _allTransactions = resp.data!.transactions.map((tx) {
            return {
              'id': tx.id,
              'type': tx.type,
              'company': tx.company,
              'companyName': tx.companyName,
              'shares': tx.shares,
              'price': tx.price,
              'total': tx.total,
              'date': tx.date,
              'status': tx.status,
              'duration': 'All Time',
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _allTransactions = [];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _allTransactions = [];
          _isLoading = false;
        });
      }
    }
  }

  /// Exact Figma currency formatter (Section 7 `de(e.total)`)
  static String formatCurrency(num amount) {
    final absVal = amount.abs();
    if (absVal >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (absVal >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(2)} L';
    } else if (absVal >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return '₹${amount.toStringAsFixed(0)}';
    }
  }

  static String formatFullIndianRupees(double value) {
    final absVal = value.abs().round();
    final s = absVal.toString();
    if (s.length <= 3) return '₹$s';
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
    return '₹${buf.toString()}';
  }

  List<Map<String, dynamic>> _getFilteredTransactions() {
    return _allTransactions.where((txn) {
      // 1. Duration filter
      if (_selectedDuration == 'Last 30 Days') {
        if (txn['duration'] != 'Last 30 Days' && txn['duration'] != 'All Time') return false;
      } else if (_selectedDuration == 'Last 3 Months') {
        if (txn['duration'] != 'Last 30 Days' && txn['duration'] != 'Last 3 Months' && txn['duration'] != 'All Time') return false;
      }
      // 2. Type filter
      if (_selectedType != 'All Types') {
        if (txn['type'].toString().toLowerCase() != _selectedType.toLowerCase()) return false;
      }
      return true;
    }).toList();
  }

  void _showTransactionDetails(Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final total = (item['total'] as num).toDouble();
        final shares = item['shares'] as int;
        final price = (item['price'] as num).toDouble();
        final statusStr = item['status'].toString();

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderSubtle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item['type'].toString().toUpperCase()} ${item['company']}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navyText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item['id'] as String,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  _buildStatusBadge(statusStr),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 14),

              Text(
                item['companyName'] as String,
                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.navyText),
              ),
              const SizedBox(height: 4),
              Text(
                'Execution Date: ${item['date']}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Column(
                  children: [
                    _buildModalRow('Shares / Quantity', '$shares Shares'),
                    if (price > 0) _buildModalRow('Price Per Share', '₹${price.toStringAsFixed(2)}'),
                    if (total > 0)
                      _buildModalRow('Total Consideration', formatFullIndianRupees(total), isBold: true),
                    const Divider(height: 14, color: AppColors.divider),
                    _buildModalRow('Settlement Status', statusStr.toUpperCase(), isBold: true),
                    _buildModalRow('Exchange / Venue', 'Internal Matching Engine'),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Downloading Transaction Slip ${item['id']}...'),
                      backgroundColor: AppColors.navyDark,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Download Transaction Slip (PDF)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModalRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold ? AppColors.navyText : AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: AppColors.navyText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final s = status.toLowerCase();
    final bool isPositive = s == 'completed' || s == 'settled' || s == 'transferred' || s == 'verified';
    final Color textColor = isPositive ? const Color(0xFF059669) : const Color(0xFFD97706);
    final Color bgColor = isPositive ? const Color(0x1A10B981) : const Color(0x1AF59E0B);
    final Color borderColor = isPositive ? const Color(0x3310B981) : const Color(0x33F59E0B);

    final displayLabel = s.substring(0, 1).toUpperCase() + s.substring(1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        displayLabel,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _getFilteredTransactions();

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
          'Transaction Statement',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              // 1. Duration filter pills (Figma 7.9)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _durations.map((duration) {
                    final isSelected = _selectedDuration == duration;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedDuration = duration;
                          });
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryBlue : Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: isSelected ? Colors.transparent : AppColors.borderSubtle,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            duration,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),

              // 2. Type filter tags (Figma 7.9)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _typeFilters.map((type) {
                    final isSelected = _selectedType == type;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedType = type;
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primaryBlue.withValues(alpha: 0.12) : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            type,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? AppColors.primaryBlue : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // 3. Transactions count & Download row (Figma 7.9)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${filtered.length} transactions',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Downloading Transaction Statement ($_selectedDuration)...'),
                          backgroundColor: AppColors.navyDark,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Row(
                        children: const [
                          Icon(Icons.download_rounded, size: 15, color: AppColors.primaryBlue),
                          SizedBox(width: 4),
                          Text(
                            'Download',
                            style: TextStyle(
                              fontSize: 12,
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

              // 4. Transaction List Container (Figma 7.9)
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primaryBlue),
                  ),
                )
              else if (filtered.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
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
                  child: const Center(
                    child: Text(
                      'No transactions found for this period.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
              else
                Container(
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
                  child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final type = item['type'].toString().toLowerCase();
                    final bool isBuy = type == 'buy';
                    final bool isSell = type == 'sell';
                    final total = (item['total'] as num).toDouble();

                    // Icon container matching Figma 7.9:
                    // buy: bg-emerald-500/10 text-emerald-400 '↑'
                    // sell: bg-red-500/10 text-red-400 '↓'
                    // transfer/settlement: bg-blue-500/10 text-blue-400 '⇄'
                    final Color iconBg = isBuy
                        ? const Color(0x1A10B981)
                        : isSell
                            ? const Color(0x1AE11D48)
                            : const Color(0x1A2563EB);
                    final Color iconColor = isBuy
                        ? AppColors.stockGreen
                        : isSell
                            ? AppColors.stockRed
                            : AppColors.primaryBlue;
                    final String arrowSymbol = isBuy
                        ? '↑'
                        : isSell
                            ? '↓'
                            : '⇄';

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _showTransactionDetails(item),
                        borderRadius: BorderRadius.vertical(
                          top: index == 0 ? const Radius.circular(16) : Radius.zero,
                          bottom: index == filtered.length - 1 ? const Radius.circular(16) : Radius.zero,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              // Type Icon
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: iconBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  arrowSymbol,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: iconColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Info Column
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.navyText,
                                        ),
                                        children: [
                                          TextSpan(
                                            text: item['type'].toString().substring(0, 1).toUpperCase() +
                                                item['type'].toString().substring(1).toLowerCase(),
                                          ),
                                          const TextSpan(text: ' '),
                                          TextSpan(
                                            text: item['company'] as String,
                                            style: const TextStyle(
                                              color: AppColors.primaryBlue,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item['id']} · ${item['date']}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Right total & status badge
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (total > 0) ...[
                                    Text(
                                      formatCurrency(total),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        fontFamily: 'monospace',
                                        color: AppColors.navyText,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                  ],
                                  _buildStatusBadge(item['status'] as String),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
