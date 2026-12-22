import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../services/mobile_trade_api_service.dart';
import 'negotiation_screen.dart';
import 'order_lifecycle_screen.dart';

/// Screen 4.8: Order Details (Figma Reference: 04 — Trading / 4.8 Order Details)
///
/// Features:
/// - Order header with order ID, Type & Company, and Status pill badge
/// - Card 1: Order Information (Company, Type, Quantity, Price, Total Value, Placed On)
/// - Card 2: Trade & Status (Trade ID, Negotiation Status, Escrow Status, Transfer Status, Settlement Status)
/// - Action Buttons: "View Negotiation", "Cancel Order", and "Track Lifecycle"
class OrderDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const OrderDetailsScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late String _currentStatus;
  late Map<String, dynamic> _currentOrder;

  @override
  void initState() {
    super.initState();
    _currentOrder = Map<String, dynamic>.from(widget.order);
    _currentStatus = _currentOrder['status'] as String? ?? 'Open';
    _fetchLiveDetails();
  }

  Future<void> _fetchLiveDetails() async {
    final orderId = _currentOrder['orderId'] as int?;
    final orderNo = _currentOrder['id'] as String?;
    if (orderId == null && (orderNo == null || orderNo.isEmpty)) return;

    try {
      final resp = await MobileTradeApiService.instance.getOrderDetails(
        orderId: orderId,
        orderNo: orderNo,
      );
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        final d = resp.data!;
        setState(() {
          _currentStatus = d.statusBadge;
          _currentOrder['status'] = d.statusBadge;
          _currentOrder['company'] = d.companyName;
          _currentOrder['symbol'] = d.symbol;
          _currentOrder['qty'] = d.quantity;
          _currentOrder['price'] = d.price;
          _currentOrder['total'] = d.totalValue;
          _currentOrder['date'] = d.placedOnFormatted;
          _currentOrder['tradeId'] = d.tradeId;
          _currentOrder['negotiationStatus'] = d.negotiationStatus;
          _currentOrder['escrowStatus'] = d.escrowStatus;
          _currentOrder['transferStatus'] = d.transferStatus;
          _currentOrder['settlementStatus'] = d.settlementStatus;
        });
        return;
      }
    } catch (_) {}
  }

  void _confirmCancelOrder() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Cancel Order?',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
            fontSize: 17,
          ),
        ),
        content: Text(
          'Are you sure you want to cancel order ${_currentOrder['id']}? Any locked funds or shares will be released immediately.',
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF64748B),
            height: 1.4,
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Keep Order',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _currentStatus = 'Cancelled';
                _currentOrder['status'] = 'Cancelled';
                _currentOrder['settlementStatus'] = 'Cancelled';
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Order ${_currentOrder['id']} has been cancelled.'),
                  backgroundColor: const Color(0xFFDC2626),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Cancel Order', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color border;
    Color text;

    switch (status.toLowerCase()) {
      case 'completed':
        bg = const Color(0xFFECFDF5);
        border = const Color(0xFFA7F3D0);
        text = const Color(0xFF059669);
        break;
      case 'negotiation':
      case 'pending':
        bg = const Color(0xFFEFF6FF);
        border = const Color(0xFFBFDBFE);
        text = const Color(0xFF2563EB);
        break;
      case 'escrow':
        bg = const Color(0xFFFFFBEB);
        border = const Color(0xFFFDE68A);
        text = const Color(0xFFD97706);
        break;
      case 'cancelled':
        bg = const Color(0xFFFEF2F2);
        border = const Color(0xFFFECACA);
        text = const Color(0xFFDC2626);
        break;
      case 'open':
      default:
        bg = const Color(0xFFF0FDF4);
        border = const Color(0xFFBBF7D0);
        text = const Color(0xFF0284C7);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: text,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: Color(0xFFF1F5F9)),
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.navyText,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(num value) {
    final parts = value.toStringAsFixed(2).split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    final reg = RegExp(r'(\d+?)(?=(\d\d)+(\d)(?!\d))');
    final formattedInt = intPart.replaceAllMapped(reg, (Match m) => '${m[1]},');
    return '₹$formattedInt.$decPart';
  }

  @override
  Widget build(BuildContext context) {
    final order = _currentOrder;
    final isBuy = (order['type'] as String).toLowerCase() == 'buy';
    final qty = order['qty'] ?? 100;
    final price = (order['price'] as num?)?.toDouble() ?? 0.0;
    final total = (order['total'] as num?)?.toDouble() ?? (qty * price);
    final isNegotiation = _currentStatus.toLowerCase() == 'negotiation' ||
        _currentStatus.toLowerCase() == 'pending';
    final isCancellable = _currentStatus.toLowerCase() == 'open' ||
        _currentStatus.toLowerCase() == 'negotiation' ||
        _currentStatus.toLowerCase() == 'pending';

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
          'Order Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Order Header (Figma 4.8)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order['id'] as String? ?? (order['orderId'] != null ? 'ORD-${order['orderId']}' : 'Order'),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w600,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: isBuy ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              isBuy ? 'BUY' : 'SELL',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isBuy ? const Color(0xFF059669) : const Color(0xFFDC2626),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              order['company'] as String? ?? order['symbol'] as String? ?? 'Atirath Group',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navyText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(_currentStatus),
              ],
            ),
            const SizedBox(height: 16),

            // Card 1: Order Information (Figma 4.8)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Order Information',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildDetailRow('Company', order['company'] as String? ?? (order['symbol'] as String? ?? 'Atirath Group')),
                  _buildDetailRow('Type', '${isBuy ? 'Buy' : 'Sell'} — ${order['orderType'] ?? 'Limit'}'),
                  _buildDetailRow('Quantity', '$qty shares'),
                  _buildDetailRow('Price', _formatCurrency(price)),
                  _buildDetailRow('Total Value', _formatCurrency(total)),
                  _buildDetailRow('Placed On', order['date'] as String? ?? 'Today', isLast: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 2: Trade & Status (Figma 4.8)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Trade & Status',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildDetailRow(
                    'Trade ID',
                    (order['tradeId'] as String?)?.isNotEmpty == true ? order['tradeId'] as String : '—',
                  ),
                  _buildDetailRow(
                    'Negotiation Status',
                    order['negotiationStatus'] as String? ?? (isNegotiation ? 'Pending Response' : 'Not Applicable'),
                  ),
                  _buildDetailRow(
                    'Escrow Status',
                    order['escrowStatus'] as String? ?? 'Not Initiated',
                  ),
                  _buildDetailRow(
                    'Transfer Status',
                    order['transferStatus'] as String? ?? 'Not Initiated',
                  ),
                  _buildDetailRow(
                    'Settlement Status',
                    order['settlementStatus'] as String? ?? 'Pending',
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons (Figma 4.8)
            Row(
              children: [
                // View Negotiation (if in negotiation) or Track Lifecycle
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        if (isNegotiation) {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const NegotiationScreen()),
                          );
                        } else {
                          // Track lifecycle
                          final stock = order['stock'] is Stock
                              ? order['stock'] as Stock
                              : Stock.fromDto({
                                  'symbol': (_currentOrder['symbol'] as String? ?? ''),
                                  'name': (_currentOrder['company'] as String? ?? ''),
                                  'price': (_currentOrder['price'] as num?)?.toDouble() ?? 0.0,
                                });
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => OrderLifecycleScreen(
                                orderId: order['id'] as String? ?? (order['orderId'] != null ? 'ORD-${order['orderId']}' : ''),
                                stock: stock,
                                isBuy: isBuy,
                                quantity: qty is int ? qty : 0,
                                price: price,
                                status: _currentStatus,
                              ),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isNegotiation
                            ? const Color(0xFFF5F3FF)
                            : AppColors.primaryBlue,
                        foregroundColor: isNegotiation
                            ? const Color(0xFF7C3AED)
                            : Colors.white,
                        elevation: 0,
                        side: isNegotiation
                            ? const BorderSide(color: Color(0xFFDDD6FE), width: 1.2)
                            : BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isNegotiation ? 'View Negotiation' : 'Track Lifecycle',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                if (isCancellable) ...[
                  const SizedBox(width: 12),
                  // Cancel Order Button (Figma 4.8)
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: _confirmCancelOrder,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                          side: const BorderSide(color: Color(0xFFFECACA), width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Cancel Order',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
