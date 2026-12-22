import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/mobile_trade_models.dart';
import '../models/stock_model.dart';
import '../services/mobile_trade_api_service.dart';
import 'order_lifecycle_screen.dart';
import 'negotiation_screen.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  int _activeFilterIndex = 0;
  final List<String> _filters = ['All', 'Open', 'Pending', 'Completed', 'Cancelled'];

  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  String _formatOrderDate(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '-';
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) return trimmed;
    final local = parsed.toLocal();
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final min = local.minute.toString().padLeft(2, '0');
    final amPm = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day.toString().padLeft(2, '0')} ${months[local.month - 1]} ${local.year}, ${hour12.toString().padLeft(2, '0')}:$min $amPm';
  }

  String _formatStatusBadge(String rawStatus, [String? existingBadge]) {
    if (existingBadge != null && existingBadge.trim().isNotEmpty) {
      return existingBadge.trim();
    }
    switch (rawStatus.trim().toUpperCase()) {
      case 'IN_ESCROW':
        return 'In Escrow';
      case 'PENDING_MATCH':
        return 'Pending Match';
      case 'PARTIALLY_FILLED':
        return 'Partially Filled';
      case 'COMPLETED':
      case 'EXECUTED':
        return 'Completed';
      case 'CANCELLED':
        return 'Cancelled';
      case 'REJECTED':
        return 'Rejected';
      case 'OPEN':
        return 'Open';
      case 'PENDING':
        return 'Pending';
      default:
        final s = rawStatus.trim();
        return s.isEmpty ? 'Pending' : '${s[0].toUpperCase()}${s.substring(1).toLowerCase()}';
    }
  }

  Map<String, dynamic> _mapOrderCardToMap(MobileOrderCardData o) {
    final stock = Stock.fromDto({
      'symbol': o.symbol,
      'name': o.companyName,
      'price': o.price,
    });
    final st = o.status.toUpperCase();
    final isExecuted = st == 'EXECUTED' || st == 'COMPLETED' || st == 'SETTLED';
    final isCancelled = st == 'CANCELLED' || st == 'REJECTED';
    final isBuy = o.side.toUpperCase() == 'BUY';

    final negStatus = isExecuted ? 'Settled' : (isCancelled ? 'Not Applicable' : 'Awaiting Match');
    final escStatus = isExecuted ? 'Settled' : (isCancelled ? 'Released' : (isBuy ? 'Funds Blocked' : 'Shares Locked'));
    final transStatus = isExecuted ? 'Completed' : (isCancelled ? 'Not Initiated' : 'Pending');
    final settleStatus = isExecuted ? 'Completed (T+2)' : (isCancelled ? 'Cancelled' : 'Pending');

    return {
      'id': o.orderNo.isNotEmpty ? o.orderNo : 'ORD-${o.orderId}',
      'orderId': o.orderId,
      'tradeId': isExecuted ? 'TRD-${o.orderId}' : '—',
      'type': o.side.toLowerCase(),
      'company': o.companyName.isNotEmpty ? o.companyName : o.symbol,
      'symbol': o.symbol,
      'qty': o.quantity,
      'price': o.price,
      'total': o.orderValue > 0 ? o.orderValue : (o.quantity * o.price),
      'orderType': o.orderType.isNotEmpty ? o.orderType : 'Limit',
      'date': _formatOrderDate(o.orderDateFormatted),
      'rawStatus': o.status,
      'status': _formatStatusBadge(o.status, o.statusBadge),
      'negotiationStatus': negStatus,
      'escrowStatus': escStatus,
      'transferStatus': transStatus,
      'settlementStatus': settleStatus,
      'stock': stock,
    };
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    try {
      final merged = await MobileTradeApiService.instance.getMergedOrders();
      if (!mounted) return;

      setState(() {
        _orders = (merged ?? const <MobileOrderCardData>[])
            .map(_mapOrderCardToMap)
            .toList();
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _orders = [];
          _isLoading = false;
        });
      }
    }
  }

  void _showOrderDetailsBottomSheet(Map<String, dynamic> order) {
    final isBuy = order['type'] == 'buy';
    final status = order['status'] as String;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.grayBorderMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header (Figma 4.8)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order['id'] as String,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${(order['type'] as String).toUpperCase()} ${order['symbol']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navyText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(status),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 14),

            // Order Information Card (Figma 4.8)
            const Text(
              'Order Information',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.navyText),
            ),
            const SizedBox(height: 10),
            _buildDetailRow('Company', order['company'] as String),
            _buildDetailRow('Order Type', '${isBuy ? 'Buy' : 'Sell'} — ${order['orderType']}'),
            _buildDetailRow('Quantity', '${order['qty']} Shares'),
            _buildDetailRow('Price', '₹${(order['price'] as double).toStringAsFixed(2)}'),
            _buildDetailRow('Total Value', '₹${(order['total'] as double).toStringAsFixed(2)}'),
            _buildDetailRow('Placed On', order['date'] as String),

            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 14),

            // Trade & Status Breakdown (Figma 4.8)
            const Text(
              'Trade & Execution Status',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.navyText),
            ),
            const SizedBox(height: 10),
            _buildDetailRow('Trade ID', order['tradeId'] as String),
            _buildDetailRow('Negotiation Status', status == 'Open' ? 'Awaiting Match' : (status == 'Pending' ? 'In Negotiation' : 'Settled')),
            _buildDetailRow('Escrow Status', status == 'Completed' ? 'Released' : (status == 'Pending' ? 'Funded' : 'Not Initiated')),
            _buildDetailRow('Settlement Status', status == 'Completed' ? 'Completed (T+2)' : 'Pending'),

            const SizedBox(height: 20),

            // Action Buttons (Figma 4.8)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderLifecycleScreen(
                              orderId: order['id'] as String,
                              numericOrderId: order['orderId'] as int?,
                              stock: order['stock'] as Stock,
                              isBuy: isBuy,
                              quantity: order['qty'] as int,
                              price: order['price'] as double,
                              status: status,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Track Lifecycle', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 46,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const NegotiationScreen()),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.stockPurple,
                      side: const BorderSide(color: AppColors.stockPurpleBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Negotiation', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.navyText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;

    final s = status.toLowerCase();
    if (s == 'completed' || s == 'executed' || s == 'settled') {
      bg = AppColors.greenLightTint;
      text = AppColors.stockGreen;
    } else if (s == 'in escrow' || s == 'in_escrow' || s == 'escrow') {
      bg = AppColors.amberLightSurface;
      text = AppColors.deepAmber;
    } else if (s == 'cancelled' || s == 'canceled' || s == 'rejected') {
      bg = AppColors.redLightSurface;
      text = AppColors.stockRed;
    } else if (s == 'negotiation' || s == 'pending' || s == 'pending match' || s == 'partially filled') {
      bg = AppColors.metricCardBgBlue;
      text = AppColors.primaryBlue;
    } else {
      bg = const Color(0xFFF0FDF4);
      text = const Color(0xFF0284C7);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: text,
        ),
      ),
    );
  }

  bool _matchesOrderFilter(Map<String, dynamic> order, String filterLabel) {
    final selected = filterLabel.toLowerCase();
    if (selected == 'all') return true;

    final raw = (order['rawStatus'] as String? ?? '').trim().toLowerCase();
    final badge = (order['status'] as String? ?? '').trim().toLowerCase();

    if (selected == 'open') {
      return raw == 'open' ||
          raw == 'pending' ||
          raw == 'pending_match' ||
          raw == 'partially_filled' ||
          raw == 'active' ||
          badge.contains('open') ||
          badge.contains('match') ||
          badge.contains('partial');
    }
    if (selected == 'pending') {
      return raw == 'pending' ||
          raw == 'in_escrow' ||
          raw == 'in_progress' ||
          raw == 'negotiation' ||
          raw == 'in_negotiation' ||
          raw == 'pending_match' ||
          raw == 'partially_filled' ||
          badge.contains('pend') ||
          badge.contains('escrow') ||
          badge.contains('negot') ||
          badge.contains('progress');
    }
    if (selected == 'completed') {
      return raw == 'completed' ||
          raw == 'executed' ||
          raw == 'filled' ||
          raw == 'settled' ||
          badge.contains('complet') ||
          badge.contains('execut') ||
          badge.contains('settl');
    }
    if (selected == 'cancelled') {
      return raw == 'cancelled' ||
          raw == 'canceled' ||
          raw == 'rejected' ||
          raw == 'expired' ||
          badge.contains('cancel') ||
          badge.contains('reject') ||
          badge.contains('expir');
    }
    return raw == selected || badge == selected;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _orders
        .where((o) => _matchesOrderFilter(o, _filters[_activeFilterIndex]))
        .toList();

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
          'My Orders',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Tabs (Figma 4.7)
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
                      onSelected: (_) => setState(() => _activeFilterIndex = idx),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.borderSubtle),

          // Orders List (Figma 4.7)
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.slateGray400),
                        SizedBox(height: 12),
                        Text(
                          'No orders in this status',
                          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadOrders,
                    color: AppColors.primaryBlue,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final order = filtered[index];
                      final isBuy = order['type'] == 'buy';
                      final status = order['status'] as String;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => OrderLifecycleScreen(
                                  orderId: order['id'] as String,
                                  numericOrderId: order['orderId'] as int?,
                                  stock: order['stock'] as Stock,
                                  isBuy: isBuy,
                                  quantity: order['qty'] as int,
                                  price: order['price'] as double,
                                  status: status,
                                ),
                              ),
                            );
                          },
                          onLongPress: () => _showOrderDetailsBottomSheet(order),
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
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: isBuy ? AppColors.greenLightTint : AppColors.redLightSurface,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              (order['type'] as String).toUpperCase(),
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w800,
                                                color: isBuy ? AppColors.stockGreen : AppColors.stockRed,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              order['company'] as String,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.navyText,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _buildStatusBadge(status),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${order['qty']} shares @ ₹${(order['price'] as double).toStringAsFixed(2)}',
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
                                            order['id'] as String,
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
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '₹${(order['total'] as double).toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.navyText,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          order['date'] as String,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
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
          ),
        ],
      ),
    );
  }
}
