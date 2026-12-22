import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/api_response_model.dart';
import '../models/mobile_escrow_models.dart';
import '../models/mobile_portfolio_models.dart';
import '../models/mobile_transaction_models.dart';
import '../services/mobile_escrow_api_service.dart';
import '../services/mobile_portfolio_api_service.dart';
import '../services/mobile_transaction_api_service.dart';

/// Activity Item model for Recent Portfolio Activities
class PortfolioActivityItem {
  final String id;
  final String title;
  final String subtitle;
  final String date;
  final String time;
  final String category; // 'shares', 'locked', 'transfer', 'settlement', 'payment'
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String? refId;
  final String? dematFolio;
  final String? status;

  const PortfolioActivityItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.time,
    required this.category,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    this.refId,
    this.dematFolio,
    this.status,
  });
}

class RecentActivitiesScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const RecentActivitiesScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<RecentActivitiesScreen> createState() => _RecentActivitiesScreenState();
}

class _RecentActivitiesScreenState extends State<RecentActivitiesScreen> {
  int _selectedFilterIndex = 0;
  final List<String> _filters = ['All', 'Shares', 'Locked', 'Transfers', 'Settlements', 'Payments'];

  List<PortfolioActivityItem> _allActivities = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        MobileTransactionApiService.instance.getMobileTransactions(),
        MobilePortfolioApiService.instance.getMobilePortfolio(),
        MobileEscrowApiService.instance.getEscrowDashboard(),
      ]);

      if (!mounted) return;

      final txResp = results[0] as ApiResponse<MobileTransactionsPageData>;
      final portfolioResp = results[1] as ApiResponse<MobilePortfolioData>;
      final escrowResp = results[2] as ApiResponse<EscrowDashboardData>;

      final List<PortfolioActivityItem> items = [];
      final Set<String> seenOrderRefs = {};

      if (txResp.success && txResp.data != null) {
        for (final tx in txResp.data!.transactions) {
          if (tx.orderId != null) {
            seenOrderRefs.add('ORD-${tx.orderId}');
            seenOrderRefs.add('${tx.orderId}');
          }
          if (tx.id.isNotEmpty) {
            seenOrderRefs.add(tx.id);
          }
          items.add(_mapTransactionToActivity(tx));
        }
      }

      if (escrowResp.success && escrowResp.data != null) {
        for (final e in escrowResp.data!.activeEscrows) {
          final statusUpper = e.statusBadge.toUpperCase();
          final isPayment = statusUpper.contains('PAY') || statusUpper.contains('FUND');
          items.add(
            PortfolioActivityItem(
              id: e.escrowId.isNotEmpty ? e.escrowId : 'ESCROW',
              title: e.statusLabel.isNotEmpty ? e.statusLabel : 'Escrow Active',
              subtitle: '${e.sharesCount} shares - ${e.companyName}${e.totalAmount.isNotEmpty ? ' (${e.totalAmount})' : ''}',
              date: e.settlementDeadline.isNotEmpty ? e.settlementDeadline : '-',
              time: '',
              category: isPayment ? 'payments' : 'locked',
              icon: isPayment ? Icons.currency_rupee_rounded : Icons.hourglass_top_rounded,
              iconColor: isPayment ? const Color(0xFF7B1FA2) : const Color(0xFFD97706),
              iconBgColor: isPayment ? const Color(0xFFF3E5F5) : const Color(0xFFFFF3E0),
              refId: e.escrowId.isNotEmpty ? e.escrowId : null,
              dematFolio: e.counterpartyName.isNotEmpty ? e.counterpartyName : null,
              status: e.statusBadge.isNotEmpty ? e.statusBadge : 'In Escrow',
            ),
          );
        }

        for (final s in escrowResp.data!.recentlySettled) {
          items.add(
            PortfolioActivityItem(
              id: s.settlementId.isNotEmpty ? s.settlementId : s.escrowId,
              title: 'Settlement Completed',
              subtitle: '${s.sharesCount} shares - ${s.companyName}${s.totalAmount.isNotEmpty ? ' (${s.totalAmount})' : ''}',
              date: s.settledAt.isNotEmpty ? s.settledAt : '-',
              time: '',
              category: 'settlements',
              icon: Icons.article_rounded,
              iconColor: const Color(0xFF1976D2),
              iconBgColor: const Color(0xFFE3F2FD),
              refId: s.escrowId.isNotEmpty ? s.escrowId : (s.settlementId.isNotEmpty ? s.settlementId : null),
              status: s.statusBadge.isNotEmpty ? s.statusBadge : 'Settled',
            ),
          );
        }
      }

      if (portfolioResp.success && portfolioResp.data != null) {
        for (final h in portfolioResp.data!.holdings) {
          if (h.locked > 0) {
            items.add(
              PortfolioActivityItem(
                id: 'LCK-${h.code}',
                title: 'Shares Locked',
                subtitle: '${h.locked} shares - ${h.name}',
                date: '-',
                time: '',
                category: 'locked',
                icon: Icons.hourglass_top_rounded,
                iconColor: const Color(0xFFD97706),
                iconBgColor: const Color(0xFFFFF3E0),
                dematFolio: h.symbol,
                status: 'Locked',
              ),
            );
          }
        }

        for (final o in portfolioResp.data!.orders) {
          final orderRef = o.orderNo.isNotEmpty ? o.orderNo : 'ORD-${o.orderId}';
          if (seenOrderRefs.contains(orderRef) || seenOrderRefs.contains('${o.orderId}')) {
            continue;
          }
          items.add(_mapOrderToActivity(o, orderRef));
        }
      }

      setState(() {
        _allActivities = items;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _allActivities = [];
          _isLoading = false;
        });
      }
    }
  }

  PortfolioActivityItem _mapTransactionToActivity(MobileTransactionModel tx) {
    final typeLower = tx.type.trim().toLowerCase();
    final statusLower = tx.status.trim().toLowerCase();
    final statusLabel = tx.status.isNotEmpty
        ? '${tx.status[0].toUpperCase()}${tx.status.substring(1)}'
        : 'Settled';

    if (statusLower.contains('settl')) {
      return PortfolioActivityItem(
        id: tx.id.isNotEmpty ? tx.id : 'TX-${tx.orderId ?? ''}',
        title: 'Settlement Completed',
        subtitle: '${tx.shares} shares - ${tx.companyName}',
        date: tx.date,
        time: '',
        category: 'settlements',
        icon: Icons.article_rounded,
        iconColor: const Color(0xFF1976D2),
        iconBgColor: const Color(0xFFE3F2FD),
        refId: tx.orderId != null ? 'ORD-${tx.orderId}' : tx.id,
        dematFolio: tx.company,
        status: statusLabel,
      );
    }
    if (typeLower.contains('escrow') || statusLower.contains('lock') || statusLower.contains('escrow')) {
      return PortfolioActivityItem(
        id: tx.id.isNotEmpty ? tx.id : 'TX-${tx.orderId ?? ''}',
        title: 'Shares Locked',
        subtitle: '${tx.shares} shares - ${tx.companyName}',
        date: tx.date,
        time: '',
        category: 'locked',
        icon: Icons.hourglass_top_rounded,
        iconColor: const Color(0xFFD97706),
        iconBgColor: const Color(0xFFFFF3E0),
        refId: tx.orderId != null ? 'ORD-${tx.orderId}' : tx.id,
        dematFolio: tx.company,
        status: statusLabel,
      );
    }
    if (typeLower.contains('pay') || typeLower.contains('dividend')) {
      return PortfolioActivityItem(
        id: tx.id.isNotEmpty ? tx.id : 'TX-${tx.orderId ?? ''}',
        title: 'Payment Released',
        subtitle: '${tx.formattedTotal} - ${tx.companyName}',
        date: tx.date,
        time: '',
        category: 'payments',
        icon: Icons.currency_rupee_rounded,
        iconColor: const Color(0xFF7B1FA2),
        iconBgColor: const Color(0xFFF3E5F5),
        refId: tx.orderId != null ? 'ORD-${tx.orderId}' : tx.id,
        dematFolio: tx.company,
        status: statusLabel,
      );
    }
    if (typeLower.contains('transfer') || (!tx.isBuy && typeLower == 'sell')) {
      return PortfolioActivityItem(
        id: tx.id.isNotEmpty ? tx.id : 'TX-${tx.orderId ?? ''}',
        title: typeLower.contains('transfer') ? 'Shares Transferred' : 'Shares Sold',
        subtitle: '${tx.shares} shares - ${tx.companyName}',
        date: tx.date,
        time: '',
        category: 'transfers',
        icon: Icons.swap_horiz_rounded,
        iconColor: const Color(0xFF00796B),
        iconBgColor: const Color(0xFFE0F2F1),
        refId: tx.orderId != null ? 'ORD-${tx.orderId}' : tx.id,
        dematFolio: tx.company,
        status: statusLabel,
      );
    }

    return PortfolioActivityItem(
      id: tx.id.isNotEmpty ? tx.id : 'TX-${tx.orderId ?? ''}',
      title: 'Shares Received',
      subtitle: '${tx.shares} shares - ${tx.companyName}',
      date: tx.date,
      time: '',
      category: 'shares',
      icon: Icons.add,
      iconColor: const Color(0xFF0F766E),
      iconBgColor: const Color(0xFFE8F5E9),
      refId: tx.orderId != null ? 'ORD-${tx.orderId}' : tx.id,
      dematFolio: tx.company,
      status: statusLabel,
    );
  }

  PortfolioActivityItem _mapOrderToActivity(MobileOrderRowModel o, String orderRef) {
    final sideLower = o.orderSide.trim().toLowerCase();
    final statusLower = o.status.trim().toLowerCase();
    final isBuy = sideLower == 'buy';
    final isEscrow = statusLower.contains('escrow') || statusLower.contains('lock');
    final isSettled = statusLower.contains('settl') || statusLower.contains('complet') || statusLower.contains('execut');

    final String category;
    final String title;
    final IconData icon;
    final Color iconColor;
    final Color iconBgColor;

    if (isEscrow) {
      category = 'locked';
      title = 'Shares Locked';
      icon = Icons.hourglass_top_rounded;
      iconColor = const Color(0xFFD97706);
      iconBgColor = const Color(0xFFFFF3E0);
    } else if (isSettled) {
      category = 'settlements';
      title = 'Settlement Completed';
      icon = Icons.article_rounded;
      iconColor = const Color(0xFF1976D2);
      iconBgColor = const Color(0xFFE3F2FD);
    } else if (isBuy) {
      category = 'shares';
      title = 'Buy Order (${o.symbol})';
      icon = Icons.add;
      iconColor = const Color(0xFF0F766E);
      iconBgColor = const Color(0xFFE8F5E9);
    } else {
      category = 'transfers';
      title = 'Sell Order (${o.symbol})';
      icon = Icons.swap_horiz_rounded;
      iconColor = const Color(0xFF00796B);
      iconBgColor = const Color(0xFFE0F2F1);
    }

    return PortfolioActivityItem(
      id: orderRef,
      title: title,
      subtitle: '${o.quantity} shares - ${o.companyName}',
      date: o.placedAt,
      time: '',
      category: category,
      icon: icon,
      iconColor: iconColor,
      iconBgColor: iconBgColor,
      refId: orderRef,
      dematFolio: o.symbol,
      status: o.status,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredActivities = _allActivities.where((act) {
      if (_selectedFilterIndex == 0) return true;
      final filter = _filters[_selectedFilterIndex].toLowerCase();
      return act.category.toLowerCase() == filter;
    }).toList();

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Recent Activities',
              style: TextStyle(
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
                color: AppColors.navyText,
              ),
            ),
            Text(
              'Portfolio Movements, Demat & Escrow Events',
              style: TextStyle(
                fontSize: 10.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: RefreshIndicator(
            onRefresh: _loadActivities,
            color: AppColors.primaryBlue,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              children: [
              // Filter Chips Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _filters.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final label = entry.value;
                    final isSelected = _selectedFilterIndex == idx;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(label),
                        selected: isSelected,
                        onSelected: (val) {
                          setState(() {
                            _selectedFilterIndex = idx;
                          });
                        },
                        selectedColor: AppColors.primaryBlue.withValues(alpha: 0.12),
                        backgroundColor: Colors.white,
                        checkmarkColor: AppColors.primaryBlue,
                        side: BorderSide(
                          color: isSelected ? AppColors.primaryBlue : AppColors.borderSubtle,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AppColors.primaryBlue : AppColors.navyText,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // Recent Portfolio Activity Card (Matches provided image format)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Card Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF2FE),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.history_edu_rounded,
                              color: Color(0xFF1D4ED8),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Recent Portfolio Activity',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedFilterIndex = 0;
                              });
                            },
                            child: const Text(
                              'View All',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1D4ED8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),

                    // Activity Items List
                    if (_isLoading && _allActivities.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(
                          child: CircularProgressIndicator(color: AppColors.primaryBlue),
                        ),
                      )
                    else if (filteredActivities.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Center(
                          child: Text(
                            _allActivities.isEmpty
                                ? 'No recent portfolio activities yet.'
                                : 'No activities found in this category',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredActivities.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFF1F5F9),
                        ),
                        itemBuilder: (context, index) {
                          final item = filteredActivities[index];
                          return InkWell(
                            onTap: () => _showActivityDetails(context, item),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Circular colored icon avatar
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: item.iconBgColor,
                                    ),
                                    child: Icon(
                                      item.icon,
                                      color: item.iconColor,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),

                                  // Title and Subtitle
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item.subtitle,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: Color(0xFF64748B),
                                            fontWeight: FontWeight.w400,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  // Date and Time
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        item.date,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      if (item.time.isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          item.time,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    ),
  );
}

  void _showActivityDetails(BuildContext context, PortfolioActivityItem item) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: item.iconBgColor,
                    ),
                    child: Icon(item.icon, color: item.iconColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navyText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (item.status != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.greenLightTint,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.status!,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.stockGreen,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: AppColors.borderSubtle),
              const SizedBox(height: 12),
              _buildDetailRow('Activity ID', item.id),
              if (item.refId != null) _buildDetailRow('Reference ID', item.refId!),
              if (item.dematFolio != null) _buildDetailRow('Demat / Folio Ref', item.dematFolio!),
              _buildDetailRow('Date', item.date),
              if (item.time.isNotEmpty) _buildDetailRow('Time', item.time),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Close', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.navyText),
          ),
        ],
      ),
    );
  }
}
