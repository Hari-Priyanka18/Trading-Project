import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/mobile_escrow_models.dart';
import '../models/mobile_trade_models.dart';
import '../models/stock_model.dart';
import '../services/mobile_trade_api_service.dart';
import 'negotiation_screen.dart';
import 'escrow_screen.dart';

class OrderLifecycleScreen extends StatefulWidget {
  final String orderId;
  final int? numericOrderId;
  final Stock stock;
  final bool isBuy;
  final int quantity;
  final double price;
  final String status;

  const OrderLifecycleScreen({
    super.key,
    required this.orderId,
    this.numericOrderId,
    required this.stock,
    required this.isBuy,
    required this.quantity,
    required this.price,
    this.status = 'Open',
  });

  @override
  State<OrderLifecycleScreen> createState() => _OrderLifecycleScreenState();
}

class _OrderLifecycleScreenState extends State<OrderLifecycleScreen> {
  late String _currentStatus;
  MobileOrderLifecycleData? _liveData;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.status;
    _fetchLifecycle();
  }

  Future<void> _fetchLifecycle() async {
    final hasId = widget.numericOrderId != null && widget.numericOrderId! > 0;
    if (!hasId && widget.orderId.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final resp = await MobileTradeApiService.instance.getOrderLifecycle(
        orderId: widget.numericOrderId,
        orderNo: widget.orderId,
      );
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _liveData = resp.data;
          _currentStatus = resp.data!.currentStatusTitle;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _cancelOrder() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel Order?', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navyText)),
        content: Text('Are you sure you want to cancel order ${widget.orderId}? Funds or shares locked for this order will be released immediately.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Order', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _currentStatus = 'Cancelled');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Order ${widget.orderId} has been cancelled.'),
                  backgroundColor: AppColors.stockRed,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.stockRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusLower = _currentStatus.trim().toLowerCase();
    final liveCodeUpper = (_liveData?.currentStatus ?? '').trim().toUpperCase();
    final isCompleted = statusLower == 'completed' ||
        statusLower == 'executed' ||
        statusLower == 'settled' ||
        liveCodeUpper == 'COMPLETED' ||
        liveCodeUpper == 'EXECUTED' ||
        liveCodeUpper == 'SETTLED';
    final isCancelled = statusLower == 'cancelled' ||
        statusLower == 'canceled' ||
        statusLower == 'rejected' ||
        liveCodeUpper == 'CANCELLED' ||
        liveCodeUpper == 'REJECTED';
    final isEscrowStatus = statusLower == 'in escrow' ||
        statusLower == 'in_escrow' ||
        statusLower == 'escrow' ||
        liveCodeUpper == 'IN_ESCROW';

    final List<Map<String, dynamic>> steps = (_liveData != null && _liveData!.steps.isNotEmpty)
        ? _liveData!.steps.map((s) {
            final note = s.note.isNotEmpty ? s.note : s.title;
            final ts = s.timestamp.trim();
            final desc = (ts.isNotEmpty && ts != '-') ? '$note · $ts' : note;
            return {
              'title': s.title,
              'desc': desc,
              'done': s.status.toUpperCase() == 'COMPLETED',
              'active': s.status.toUpperCase() == 'IN_PROGRESS',
            };
          }).toList()
        : [
            {'title': 'Order Placed', 'desc': 'Order registered in Internal Market', 'done': true, 'active': false},
            {'title': 'Counterparty Matching', 'desc': isCompleted ? 'Counterparty matched' : (isCancelled ? 'Order Cancelled' : 'Matching engine searching for counterparty'), 'done': isCompleted || isEscrowStatus, 'active': !isCompleted && !isCancelled && !isEscrowStatus},
            {'title': 'Negotiation (Optional)', 'desc': isCompleted ? 'Order agreed' : 'Price-quantity agreement phase', 'done': isCompleted || isEscrowStatus, 'active': false},
            {'title': 'Escrow Funded', 'desc': isCompleted ? 'Escrow completed' : (isEscrowStatus ? 'Funds locked in verified escrow' : 'Pending escrow funding'), 'done': isCompleted, 'active': isEscrowStatus},
            {'title': isCompleted ? 'Approval Completed' : 'Approval Pending', 'desc': isCompleted ? 'Counterparty & admin approved' : 'Awaiting counterparty & admin approval', 'done': isCompleted, 'active': false},
            {'title': isCompleted ? 'Share Transfer Completed' : 'Share Transfer Pending', 'desc': isCompleted ? 'Shares transferred and locked' : 'Shares will be transferred after approval', 'done': isCompleted, 'active': false},
            {'title': isCancelled ? 'Order Cancelled' : (isCompleted ? 'Settlement Completed' : 'Settlement Pending'), 'desc': isCompleted ? 'Funds and shares settled (T+2)' : (isCancelled ? 'Order was cancelled' : 'Final settlement pending'), 'done': isCompleted, 'active': false},
          ];

    final int escrowStepIndex = steps.indexWhere(
      (s) => (s['title'] as String).toLowerCase().contains('escrow'),
    );
    final int activeStepIndex = steps.indexWhere((s) => s['active'] == true);
    final bool escrowStepDone =
        escrowStepIndex != -1 && (steps[escrowStepIndex]['done'] == true);
    final bool hasCrossedEscrow = isCompleted ||
        escrowStepDone ||
        (activeStepIndex != -1 &&
            escrowStepIndex != -1 &&
            activeStepIndex > escrowStepIndex) ||
        (_liveData != null && _liveData!.currentStepIndex > 4) ||
        statusLower.contains('approv') ||
        statusLower.contains('transfer') ||
        statusLower.contains('settl');
    final bool isInEscrowStage = !hasCrossedEscrow &&
        !isCancelled &&
        (isEscrowStatus ||
            (activeStepIndex != -1 && activeStepIndex == escrowStepIndex) ||
            (_liveData != null &&
                _liveData!.currentStepIndex == 4 &&
                liveCodeUpper != 'OPEN' &&
                liveCodeUpper != 'PENDING_MATCH'));

    final isBuy = widget.isBuy;
    final totalAmount = _liveData?.totalAmount != null && _liveData!.totalAmount > 0
        ? _liveData!.totalAmount
        : (widget.quantity * widget.price);
    final compName = _liveData?.companyName ?? widget.stock.name;
    final sym = _liveData?.symbol ?? widget.stock.symbol;
    final qty = _liveData?.quantity ?? widget.quantity;
    final prc = _liveData?.price ?? widget.price;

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
          'Order Status',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(color: AppColors.primaryBlue, minHeight: 2.5),
              ),
            // Order Header Card (Figma 4.6)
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
                      Text(
                        widget.orderId,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isCancelled
                              ? AppColors.redLightSurface
                              : (isCompleted ? AppColors.stockGreenBg : AppColors.amberLightSurface),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isCancelled
                                ? AppColors.redBorderLight
                                : (isCompleted ? AppColors.stockGreenBorder : AppColors.stockAmberBorder),
                          ),
                        ),
                        child: Text(
                          _currentStatus.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isCancelled
                                ? AppColors.stockRed
                                : (isCompleted ? AppColors.stockGreen : AppColors.deepAmber),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${isBuy ? 'Buy' : 'Sell'} $qty $sym @ ₹${prc.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$compName · Total: ₹${totalAmount.toStringAsFixed(2)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Order Lifecycle Card (Figma 4.6)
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
                    'Order Lifecycle & Matching',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 16),

                  ...steps.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final step = entry.value;
                    final isDone = step['done'] as bool;
                    final isActive = step['active'] as bool;
                    final isLast = idx == steps.length - 1;

                    Color circleColor;
                    Widget circleChild;

                    if (isDone) {
                      circleColor = AppColors.stockGreen;
                      circleChild = const Icon(Icons.check, size: 14, color: Colors.white);
                    } else if (isActive) {
                      circleColor = AppColors.primaryBlue;
                      circleChild = Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      );
                    } else {
                      circleColor = AppColors.slateBorder;
                      circleChild = Text(
                        '${idx + 1}',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                      );
                    }

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: circleColor,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: circleChild,
                              ),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    color: isDone ? AppColors.stockGreen : AppColors.borderSubtle,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    step['title'] as String,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isActive || isDone ? FontWeight.w700 : FontWeight.w500,
                                      color: isActive
                                          ? AppColors.primaryBlue
                                          : (isDone ? AppColors.navyText : AppColors.textSecondary),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    step['desc'] as String,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons based on Order Lifecycle stage (Figma 4.6)
            if (hasCrossedEscrow)
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () async {
                          await _fetchLifecycle();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Order status: $_currentStatus'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                  icon: const Icon(Icons.track_changes_rounded, size: 18),
                  label: const Text(
                    'Track Order Status',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          if (isInEscrowStage) {
                            final escrowId = (_liveData?.escrow?.referenceNo.isNotEmpty ?? false)
                                ? _liveData!.escrow!.referenceNo
                                : widget.orderId;
                            final counterparty = (_liveData?.counterpartyName.isNotEmpty ?? false)
                                ? _liveData!.counterpartyName
                                : 'Atirath Liquidity Pool';
                            final deadline = (_liveData?.estimatedCompletion.isNotEmpty ?? false)
                                ? _liveData!.estimatedCompletion
                                : 'T+2 Days';
                            final statusLabel = _currentStatus.isNotEmpty ? _currentStatus : 'In Escrow';
                            final statusBadge = (_liveData?.escrow?.statusBadge.isNotEmpty ?? false)
                                ? _liveData!.escrow!.statusBadge
                                : 'IN_ESCROW';
                            final escrowItem = ActiveEscrowItem(
                              escrowId: escrowId,
                              companyName: '$compName ($sym)',
                              sharesCount: qty,
                              pricePerShare: '₹${prc.toStringAsFixed(2)}',
                              totalAmount: '₹${totalAmount.toStringAsFixed(2)}',
                              statusBadge: statusBadge,
                              statusLabel: statusLabel,
                              counterpartyName: counterparty,
                              settlementDeadline: deadline,
                              currentStepIndex: _liveData?.currentStepIndex ?? 4,
                              totalSteps: _liveData?.totalSteps ?? 7,
                            );
                            final escrowDetails = EscrowDetailsData(
                              escrowId: escrowId,
                              companyName: '$compName ($sym)',
                              sharesCount: qty,
                              pricePerShare: escrowItem.pricePerShare,
                              totalAmount: escrowItem.totalAmount,
                              feeAmount: '₹${(totalAmount - (qty * prc)).abs().toStringAsFixed(2)}',
                              netPayable: escrowItem.totalAmount,
                              buyerName: isBuy ? 'You (Buyer)' : counterparty,
                              sellerName: isBuy ? counterparty : 'You (Seller)',
                              statusBadge: statusBadge,
                              statusLabel: statusLabel,
                              timeline: steps.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final st = entry.value;
                                return EscrowTimelineStep(
                                  stepNumber: idx + 1,
                                  title: st['title'] as String,
                                  subtitle: st['desc'] as String,
                                  timestamp: '',
                                  state: (st['done'] as bool)
                                      ? 'COMPLETED'
                                      : ((st['active'] as bool) ? 'CURRENT' : 'UPCOMING'),
                                );
                              }).toList(),
                              canMakePayment: false,
                              canViewShareLock: false,
                              canViewSettlement: false,
                            );
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => EscrowScreen(
                                  orderEscrowItem: escrowItem,
                                  orderEscrowDetails: escrowDetails,
                                ),
                              ),
                            );
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const NegotiationScreen(),
                              ),
                            );
                          }
                        },
                        icon: Icon(
                          isInEscrowStage
                              ? Icons.account_balance_outlined
                              : Icons.handshake_outlined,
                          size: 18,
                        ),
                        label: Text(
                          isInEscrowStage ? 'Escrow' : 'Negotiation',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryBlue,
                          side: const BorderSide(color: AppColors.stockBlueBorder, width: 1.2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ),
                  if (!isCancelled) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          onPressed: _cancelOrder,
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text(
                            'Cancel Order',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.stockRed,
                            side: const BorderSide(color: AppColors.redBorderSubtle, width: 1.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
