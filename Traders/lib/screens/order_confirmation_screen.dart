import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/stock_model.dart';
import '../services/mobile_trade_api_service.dart';
import 'order_lifecycle_screen.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final Stock stock;
  final bool isBuy;
  final int quantity;
  final double price;
  final String orderType; // 'Market' or 'Limit'
  final double? availableFunds;

  const OrderConfirmationScreen({
    super.key,
    required this.stock,
    required this.isBuy,
    required this.quantity,
    required this.price,
    required this.orderType,
    this.availableFunds,
  });

  @override
  State<OrderConfirmationScreen> createState() => _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  bool _confirmedTerms = false;
  bool _isProcessing = false;
  bool _isExecuted = false;
  late String _orderId;
  late String _tradeId;

  String _estSettlement = '—';
  String _bankAccount = '—';
  double _brokerageFee = 0.0;
  double _gst = 0.0;
  late double _netPayable;
  bool _isSufficient = true;
  String? _reviewErrorMessage;

  @override
  void initState() {
    super.initState();
    _orderId = '';
    _tradeId = '';
    _netPayable = widget.quantity * widget.price;
    _fetchReviewDetails();
  }

  Future<void> _fetchReviewDetails() async {
    try {
      final resp = await MobileTradeApiService.instance.reviewOrder(
        symbol: widget.stock.symbol,
        side: widget.isBuy ? 'BUY' : 'SELL',
        quantity: widget.quantity,
        price: widget.price,
        orderType: widget.orderType,
      );
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        final d = resp.data!;
        setState(() {
          _brokerageFee = d.transactionFee;
          _gst = d.gst;
          _netPayable = d.totalAmount;
          _isSufficient = d.isSufficient;
          _reviewErrorMessage = !d.isSufficient && d.message.isNotEmpty
              ? d.message
              : null;
          if (d.estimatedSettlementDate.isNotEmpty) {
            _estSettlement = d.estimatedSettlementDate;
          }
          if (d.bankAccountMasked.isNotEmpty) {
            _bankAccount = d.bankAccountMasked;
          }
        });
      }
    } catch (_) {}
  }

  double get _totalAmount => widget.quantity * widget.price;

  void _onConfirmOrder() async {
    setState(() => _isProcessing = true);
    try {
      final resp = await MobileTradeApiService.instance.placeOrder(
        symbol: widget.stock.symbol,
        side: widget.isBuy ? 'BUY' : 'SELL',
        quantity: widget.quantity,
        price: widget.price,
        orderType: widget.orderType,
      );
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _orderId = resp.data!.orderNo.isNotEmpty ? resp.data!.orderNo : 'ORD-${resp.data!.orderId}';
          _tradeId = (resp.data!.tradeId != null && resp.data!.tradeId!.isNotEmpty) ? resp.data!.tradeId! : 'TRD-${resp.data!.orderId}';
          _isProcessing = false;
          _isExecuted = true;
        });
      } else {
        final msg = resp.errorMessage.isNotEmpty
            ? resp.errorMessage
            : 'Unable to place order. Please check your available shares/balance.';
        setState(() {
          _isProcessing = false;
          _reviewErrorMessage = msg;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.stockRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final msg = 'Unable to place order: $e';
        setState(() {
          _isProcessing = false;
          _reviewErrorMessage = msg;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.stockRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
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
        title: Text(
          _isExecuted ? 'Order Confirmation' : 'Review Order',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: _isExecuted ? _buildConfirmationView() : _buildReviewView(),
        ),
      ),
    );
  }

  // ===========================================================================
  // FIGMA 4.4 ORDER REVIEW VIEW
  // ===========================================================================
  Widget _buildReviewView() {
    final isBuy = widget.isBuy;
    final themeColor = isBuy ? AppColors.stockGreen : AppColors.stockRed;
    final themeBg = isBuy ? AppColors.greenLightTint : AppColors.redLightSurface;
    final userFunds = widget.availableFunds ?? 0.0;
    final balanceAfter = isBuy ? (userFunds - _totalAmount) : (userFunds + _totalAmount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Action Banner (Figma 4.4)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: themeBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: themeColor.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: themeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  isBuy ? 'BUY' : 'SELL',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.stock.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${widget.orderType} Order · Internal Matching Engine',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Order Details Card (Figma 4.4)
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
                'Order Details',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 12),
              _buildReviewRow('Company', '${widget.stock.name} (${widget.stock.symbol})'),
              _buildReviewRow('Order Type', widget.orderType),
              _buildReviewRow('Quantity', '${widget.quantity} Shares'),
              _buildReviewRow('Price per Share', '₹${widget.price.toStringAsFixed(2)}'),
              _buildReviewRow('Order Value', '₹${_totalAmount.toStringAsFixed(2)}'),
              if (_brokerageFee > 0)
                _buildReviewRow('Brokerage Fee', '₹${_brokerageFee.toStringAsFixed(2)}'),
              if (_gst > 0)
                _buildReviewRow('GST (18%)', '₹${_gst.toStringAsFixed(2)}'),
              _buildReviewRow('Total Amount', '₹${_netPayable.toStringAsFixed(2)}', isBold: true),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Settlement Details Card (Figma 4.4)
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
                'Settlement Details',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyText,
                ),
              ),
              const SizedBox(height: 12),
              _buildReviewRow('Settlement Type', 'Internal T+2 Cycle'),
              _buildReviewRow('Estimated Settlement', _estSettlement),
              _buildReviewRow(isBuy ? 'Debit Account' : 'Credit Account', _bankAccount),
              _buildReviewRow('Escrow Verification', 'Required upon matching'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Balance & Total to Pay / Receive (Figma 4.4)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isBuy ? 'Total to Pay' : 'Net Proceeds',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${_netPayable.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: isBuy ? AppColors.navyText : AppColors.stockGreen,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Funds Balance After',
                    style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${balanceAfter.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (_reviewErrorMessage != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.redLightSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.redBorderSubtle),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, size: 18, color: AppColors.stockRed),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _reviewErrorMessage!,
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

        // Confirmation Checkbox (Figma 4.4)
        InkWell(
          onTap: () => setState(() => _confirmedTerms = !_confirmedTerms),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: _confirmedTerms,
                  activeColor: AppColors.primaryBlue,
                  onChanged: (val) => setState(() => _confirmedTerms = val ?? false),
                ),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text(
                      'I confirm this order and understand that once matched, it enters the Negotiation → Escrow → Settlement workflow.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Action Buttons: Cancel and Confirm Order
        Row(
          children: [
            Expanded(
              flex: 2,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.navyText,
                    side: const BorderSide(color: AppColors.border, width: 1.5),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: ElevatedButton(
                  onPressed: (_confirmedTerms && !_isProcessing && (widget.isBuy || _isSufficient))
                      ? _onConfirmOrder
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: themeColor.withValues(alpha: 0.55),
                    disabledForegroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          isBuy ? 'Confirm Buy' : 'Confirm Sell',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // ===========================================================================
  // FIGMA 4.5 ORDER CONFIRMATION VIEW
  // ===========================================================================
  Widget _buildConfirmationView() {
    final isBuy = widget.isBuy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        // Success Circle Checkmark (Figma 4.5)
        Center(
          child: Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: AppColors.greenLightTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_rounded, color: AppColors.stockGreen, size: 52),
          ),
        ),
        const SizedBox(height: 16),

        const Center(
          child: Text(
            'Order Placed!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.navyText,
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Center(
          child: Text(
            'Your order is now open and awaiting a match in the internal pool.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Receipt Card (Figma 4.5)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSubtle, width: 1.2),
          ),
          child: Column(
            children: [
              _buildReviewRow('Order ID', _orderId),
              _buildReviewRow('Trade ID', _tradeId),
              _buildReviewRow('Company', '${widget.stock.name} (${widget.stock.symbol})'),
              _buildReviewRow('Type', '${isBuy ? 'Buy' : 'Sell'} — ${widget.orderType}'),
              _buildReviewRow('Quantity', '${widget.quantity} Shares'),
              _buildReviewRow('Limit Price', '₹${widget.price.toStringAsFixed(2)}'),
              _buildReviewRow('Total Amount', '₹${_totalAmount.toStringAsFixed(2)}', isBold: true),
              _buildReviewRow('Status', '🟡 Open (Awaiting Match)'),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Action Buttons: Track Order Status and Back to Home (Figma 4.5)
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => OrderLifecycleScreen(
                    orderId: _orderId,
                    stock: widget.stock,
                    isBuy: isBuy,
                    quantity: widget.quantity,
                    price: widget.price,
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
            child: const Text('Track Order Status', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navyText,
              side: const BorderSide(color: AppColors.grayBorderMuted),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Back to Trade Terminal', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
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
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                color: AppColors.navyText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
