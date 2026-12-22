import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/api_config.dart';
import '../core/app_colors.dart';
import '../core/auth_service.dart';
import '../models/mobile_escrow_models.dart';
import '../services/mobile_escrow_api_service.dart';
import '../services/mobile_profile_api_service.dart';
import 'main_navigation_shell.dart';

// =============================================================================
// LEGACY COMPATIBILITY MODEL
// =============================================================================
class EscrowTransaction {
  final String id;
  final String tradeId;
  final String agreementId;
  final String company;
  final String companyFullName;
  final int shares;
  final int price;
  final int amount;
  final String buyer;
  final String buyerId;
  final String seller;
  final String sellerId;
  final String status;
  final String createdAt;
  final String updatedAt;

  const EscrowTransaction({
    required this.id,
    required this.tradeId,
    required this.agreementId,
    required this.company,
    required this.companyFullName,
    required this.shares,
    required this.price,
    required this.amount,
    required this.buyer,
    required this.buyerId,
    required this.seller,
    required this.sellerId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });
}

// =============================================================================
// SCREEN 13 — ESCROW DASHBOARD (Module 5)
// Endpoint: GET /escrow/mobile/dashboard
// =============================================================================
class EscrowScreen extends StatefulWidget {
  final ActiveEscrowItem? orderEscrowItem;
  final EscrowDetailsData? orderEscrowDetails;

  const EscrowScreen({
    super.key,
    this.orderEscrowItem,
    this.orderEscrowDetails,
  });

  @override
  State<EscrowScreen> createState() => _EscrowScreenState();
}

class _EscrowScreenState extends State<EscrowScreen> {
  EscrowDashboardData? _dashboardData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  EscrowDashboardData _mergeOrderEscrow(EscrowDashboardData? base) {
    final orderItem = widget.orderEscrowItem;
    if (orderItem == null) {
      return base ??
          const EscrowDashboardData(
            activeEscrowFormatted: '0',
            pendingFundingFormatted: '0',
            inTransferFormatted: '0',
            settledMtdFormatted: '0',
            activeEscrows: [],
            recentlySettled: [],
          );
    }

    final existing = base?.activeEscrows ?? const <ActiveEscrowItem>[];
    final alreadyPresent = existing.any(
      (e) =>
          e.escrowId.trim().toUpperCase() == orderItem.escrowId.trim().toUpperCase(),
    );

    final mergedActive = alreadyPresent
        ? existing
        : <ActiveEscrowItem>[orderItem, ...existing];

    final rawActiveMetric = base?.activeEscrowFormatted.trim() ?? '0';
    final hasMetricValue = rawActiveMetric.isNotEmpty &&
        rawActiveMetric != '₹0' &&
        rawActiveMetric != '₹0.00' &&
        rawActiveMetric != '0';

    return EscrowDashboardData(
      activeEscrowFormatted:
          hasMetricValue ? rawActiveMetric : '${mergedActive.length}',
      pendingFundingFormatted: base?.pendingFundingFormatted ?? '0',
      inTransferFormatted: base?.inTransferFormatted ?? '0',
      settledMtdFormatted: base?.settledMtdFormatted ?? '0',
      activeEscrows: mergedActive,
      recentlySettled: base?.recentlySettled ?? const [],
    );
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final resp = await MobileEscrowApiService.instance.getEscrowDashboard();
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _dashboardData = _mergeOrderEscrow(resp.data);
          _isLoading = false;
        });
      } else if (widget.orderEscrowItem != null) {
        setState(() {
          _dashboardData = _mergeOrderEscrow(null);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = resp.errorMessage.isNotEmpty
              ? resp.errorMessage
              : 'Failed to retrieve escrow dashboard';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      if (widget.orderEscrowItem != null) {
        setState(() {
          _dashboardData = _mergeOrderEscrow(null);
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Network error: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Escrow & Settlement',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primaryBlue),
            tooltip: 'Refresh',
            onPressed: _loadDashboard,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.slateBorderLight, height: 1),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        color: AppColors.primaryBlue,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
            : _errorMessage != null && _dashboardData == null
                ? _buildErrorView()
                : _buildDashboardContent(),
      ),
    );
  }

  Widget _buildErrorView() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      children: [
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.stockRed),
              const SizedBox(height: 12),
              Text(
                _errorMessage ?? 'Failed to load escrow dashboard',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadDashboard,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardContent() {
    final data = _dashboardData;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. 2x2 KPI Grid (Active Escrow, Pending Funding, In Transfer, Settled MTD)
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  value: data?.activeEscrowFormatted ?? '0',
                  label: 'ACTIVE ESCROW',
                  valueColor: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildKpiCard(
                  value: data?.pendingFundingFormatted ?? '0',
                  label: 'PENDING FUNDING',
                  valueColor: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  value: data?.inTransferFormatted ?? '0',
                  label: 'IN TRANSFER',
                  valueColor: const Color(0xFF8B5CF6),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildKpiCard(
                  value: data?.settledMtdFormatted ?? '0',
                  label: 'SETTLED (MTD)',
                  valueColor: AppColors.stockGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 2. Active Escrows Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _SectionHeader(title: 'ACTIVE ESCROWS'),
              if (data != null && data.activeEscrows.isNotEmpty)
                Text(
                  '${data.activeEscrows.length} Active',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (data == null || data.activeEscrows.isEmpty)
            _buildEmptyStateCard('No active escrow transactions found.')
          else
            ...data.activeEscrows.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildActiveEscrowCard(context, e),
                )),

          const SizedBox(height: 20),

          // 3. Recently Settled Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _SectionHeader(title: 'RECENTLY SETTLED'),
              if (data != null && data.recentlySettled.isNotEmpty)
                Text(
                  '${data.recentlySettled.length} Settled',
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.stockGreen),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (data == null || data.recentlySettled.isEmpty)
            _buildEmptyStateCard('No recently settled transactions.')
          else
            ...data.recentlySettled.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildSettledRow(context, s),
                )),

          const SizedBox(height: 24),

          // Security Trust Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.stockBlueBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.stockBlueBorder),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.shield_outlined, color: AppColors.primaryBlue, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Atirath Secured Escrow & Settlement',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Funds and shares are locked securely through depository partners until both parties confirm.',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCard(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorderLight),
      ),
      alignment: Alignment.center,
      child: Text(
        message,
        style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildKpiCard({required String value, required String label, required Color valueColor}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.slateBorderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: valueColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveEscrowCard(BuildContext context, ActiveEscrowItem item) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EscrowDetailsScreen(
              escrowId: item.escrowId,
              fallbackDetails: widget.orderEscrowItem?.escrowId == item.escrowId
                  ? widget.orderEscrowDetails
                  : null,
            ),
          ),
        ).then((_) => _loadDashboard());
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slateBorderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.escrowId,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text('${item.companyName} — ${item.sharesCount} shares',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.navyText)),
                      const SizedBox(height: 2),
                      Text('Party: ${item.counterpartyName}',
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                _StatusPill(status: item.statusBadge, label: item.statusLabel),
              ],
            ),
            const Divider(height: 22, color: AppColors.slateBorderLight),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AMOUNT',
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.5)),
                      const SizedBox(height: 3),
                      Text(item.totalAmount,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.navyText)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text('RATE',
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.5)),
                      const SizedBox(height: 3),
                      Text(item.pricePerShare,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('DEADLINE',
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.5)),
                      const SizedBox(height: 3),
                      Text(item.settlementDeadline,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.navyText),
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Progress Bar / Step Indicator
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (item.currentStepIndex / item.totalSteps).clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: const Color(0xFFF1F5F9),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Step ${item.currentStepIndex} of ${item.totalSteps}',
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('View Details & Tracker',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColors.primaryBlue),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettledRow(BuildContext context, RecentlySettledItem item) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SettlementDetailsScreen(escrowId: item.escrowId, settlementId: item.settlementId),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.slateBorderLight),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.softMintBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: AppColors.stockGreen, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${item.companyName} (${item.sharesCount} shares)',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                  const SizedBox(height: 2),
                  Text('${item.settlementId} · ${item.settledAt}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Text(item.totalAmount,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.stockGreen)),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// SCREEN 14 — ESCROW DETAILS (Module 5)
// Endpoint: GET /escrow/mobile/{escrowId}/details
// =============================================================================
class EscrowDetailsScreen extends StatefulWidget {
  final String escrowId;
  final EscrowTransaction? transaction;
  final EscrowDetailsData? fallbackDetails;

  const EscrowDetailsScreen({
    super.key,
    this.escrowId = '',
    this.transaction,
    this.fallbackDetails,
  });

  @override
  State<EscrowDetailsScreen> createState() => _EscrowDetailsScreenState();
}

class _EscrowDetailsScreenState extends State<EscrowDetailsScreen> {
  EscrowDetailsData? _details;
  bool _isLoading = true;
  String? _errorMessage;

  String get targetEscrowId => widget.transaction?.id ?? widget.escrowId;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final resp = await MobileEscrowApiService.instance.getEscrowDetails(targetEscrowId);
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _details = resp.data;
          _isLoading = false;
        });
      } else if (widget.fallbackDetails != null) {
        setState(() {
          _details = widget.fallbackDetails;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to retrieve escrow details';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      if (widget.fallbackDetails != null) {
        setState(() {
          _details = widget.fallbackDetails;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Network error: $e';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Escrow Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: AppColors.primaryBlue),
            tooltip: 'Breakdown View',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EscrowStatusViewScreen(escrowId: targetEscrowId)),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primaryBlue),
            tooltip: 'Refresh',
            onPressed: _fetchDetails,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.slateBorderLight, height: 1),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchDetails,
        color: AppColors.primaryBlue,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
            : _errorMessage != null && _details == null
                ? _buildErrorView()
                : _buildContent(),
      ),
    );
  }

  Widget _buildErrorView() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: Column(
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.stockRed),
              const SizedBox(height: 12),
              Text(_errorMessage ?? 'Failed to load details', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _fetchDetails, child: const Text('Retry')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    final d = _details!;
    final targetEscrowId = d.escrowId.isNotEmpty ? d.escrowId : widget.escrowId;
    final profileName = MobileProfileApiService.instance.profileNotifier.value?.fullName ?? '';
    final authName = AuthService.instance.currentUser.fullName;
    final resolvedUserName = profileName.isNotEmpty ? profileName : authName;
    final isSeller = d.resolveIsSeller(currentUserName: resolvedUserName);
    final infoRows = <MapEntry<String, String>>[
      MapEntry('Escrow ID', targetEscrowId),
      if (d.tradeId.isNotEmpty) MapEntry('Trade ID', d.tradeId),
      if (d.agreementId.isNotEmpty) MapEntry('Agreement ID', d.agreementId),
      MapEntry('Company', d.companyName),
      MapEntry('Shares Count', '${d.sharesCount} shares'),
      MapEntry('Price per Share', d.pricePerShare),
      MapEntry('Total Amount', d.totalAmount),
      if (d.feeAmount.isNotEmpty) MapEntry('Platform Fee', d.feeAmount),
      if (d.netPayable.isNotEmpty) MapEntry('Net Payable', d.netPayable),
      MapEntry('Buyer', d.buyerName),
      MapEntry('Seller', d.sellerName),
      if (d.createdAt.isNotEmpty) MapEntry('Created', d.createdAt),
    ];

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Escrow ID + Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(targetEscrowId,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                    const SizedBox(height: 2),
                    Text('${d.companyName} Escrow',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.navyText)),
                  ],
                ),
              ),
              _StatusPill(status: d.statusBadge, label: d.statusLabel),
            ],
          ),
          const SizedBox(height: 16),

          // Card 1: Escrow Transaction Details
          _buildCard(
            title: 'Escrow Information',
            children: List.generate(infoRows.length, (i) {
              final row = infoRows[i];
              return _buildInfoRow(row.key, row.value, isLast: i == infoRows.length - 1);
            }),
          ),
          const SizedBox(height: 16),

          // Card 2: 7-Step Transaction Timeline
          _buildCard(
            title: 'Escrow Timeline',
            children: [
              _buildTimelineList(d.timeline),
            ],
          ),
          const SizedBox(height: 20),

          // Action Buttons: Seller sees only Escrow Status; Buyer sees payment, lock, transfer status & settlement
          if (isSeller) ...[
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EscrowStatusScreen(escrowId: targetEscrowId)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text('Escrow Status', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 10),
          ] else ...[
            if (d.canMakePayment) ...[
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => FundEscrowScreen(escrowId: targetEscrowId)),
                  ).then((_) => _fetchDetails());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Fund Escrow (Make Payment)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 10),
            ],

            if (d.canViewShareLock || d.canTransferShares) ...[
              Row(
                children: [
                  if (d.canViewShareLock)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ShareLockStatusScreen(escrowId: targetEscrowId)),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.primaryBlue),
                          backgroundColor: AppColors.stockBlueBg,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Share Lock Status',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
                      ),
                    ),
                  if (d.canViewShareLock && d.canTransferShares) const SizedBox(width: 10),
                  if (d.canTransferShares)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => TransferStatusScreen(escrowId: targetEscrowId)),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF7C3AED)),
                          backgroundColor: const Color(0xFFF5F3FF),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Transfer Status',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED))),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
            ],

            if (d.canViewSettlement) ...[
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SettlementDetailsScreen(escrowId: targetEscrowId)),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.stockGreen),
                  backgroundColor: AppColors.softMintBg,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('View Settlement',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.stockGreen)),
              ),
              const SizedBox(height: 10),
            ],
          ],
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildCard({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slateBorderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.navyText)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7.5),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.slateBorderLight, width: 0.8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navyText),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineList(List<EscrowTimelineStep> steps) {
    if (steps.isEmpty) {
      return const Text('No timeline steps available', style: TextStyle(fontSize: 12, color: AppColors.textSecondary));
    }

    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;
        final isDone = step.isCompleted;
        final isCurr = step.isCurrent;

        Color dotColor = const Color(0xFFE2E8F0);
        Color borderColor = AppColors.slateBorderLight;
        if (isDone) {
          dotColor = AppColors.stockGreen;
          borderColor = AppColors.stockGreen;
        } else if (isCurr) {
          dotColor = AppColors.primaryBlue;
          borderColor = AppColors.primaryBlue;
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isDone || isCurr ? dotColor : const Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                    border: Border.all(color: borderColor, width: isCurr ? 2.5 : 1),
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(Icons.check, size: 13, color: Colors.white)
                        : Text(
                            '${step.stepNumber}',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: isCurr ? Colors.white : AppColors.textSecondary,
                            ),
                          ),
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 38,
                    color: isDone ? AppColors.stockGreen.withValues(alpha: 0.4) : AppColors.slateBorderLight,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            step.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isDone || isCurr ? FontWeight.w800 : FontWeight.w600,
                              color: isCurr ? AppColors.primaryBlue : (isDone ? AppColors.navyText : AppColors.textSecondary),
                            ),
                          ),
                        ),
                        if (step.timestamp.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            step.timestamp,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: isCurr ? FontWeight.w700 : FontWeight.w500,
                              color: isCurr ? const Color(0xFFD97706) : AppColors.slateGray400,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (step.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        step.subtitle,
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

// =============================================================================
// SCREEN 15 & 16 — FUND ESCROW & PROCEED PAYMENT (Module 5)
// Endpoint: GET /escrow/mobile/{escrowId}/fund-form
// Endpoint: POST /escrow/mobile/{escrowId}/proceed-payment
// =============================================================================
class FundEscrowScreen extends StatefulWidget {
  final String escrowId;
  final EscrowTransaction? transaction;

  const FundEscrowScreen({
    super.key,
    this.escrowId = '',
    this.transaction,
  });

  @override
  State<FundEscrowScreen> createState() => _FundEscrowScreenState();
}

class _FundEscrowScreenState extends State<FundEscrowScreen> {
  FundEscrowFormData? _formData;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  String _selectedMethod = 'UPI';
  String? _selectedBankName;
  final TextEditingController _upiController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _cardExpiryController = TextEditingController();
  final TextEditingController _cardCvvController = TextEditingController();
  final TextEditingController _cardHolderController = TextEditingController();

  String get targetEscrowId => widget.transaction?.id ?? widget.escrowId;

  @override
  void initState() {
    super.initState();
    _fetchFundForm();
  }

  @override
  void dispose() {
    _upiController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    _cardHolderController.dispose();
    super.dispose();
  }

  Future<void> _fetchFundForm() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final resp = await MobileEscrowApiService.instance.getFundForm(targetEscrowId);
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _formData = resp.data;
          _isLoading = false;
          _upiController.text = resp.data!.defaultUpiId;
          if (resp.data!.availablePaymentMethods.isNotEmpty) {
            _selectedMethod = resp.data!.availablePaymentMethods.first;
          }
          if (resp.data!.registeredBanks.isNotEmpty) {
            final primaryBank = resp.data!.registeredBanks.firstWhere(
              (b) => b.isPrimary,
              orElse: () => resp.data!.registeredBanks.first,
            );
            _selectedBankName = primaryBank.bankName;
          }
        });
      } else {
        setState(() {
          _errorMessage = resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to retrieve fund escrow form';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Network error: $e';
        _isLoading = false;
      });
    }
  }

  String _normMethod(String m) {
    final up = m.trim().toUpperCase();
    if (up == 'NETBANKING' || up == 'NET_BANKING') return 'NET_BANKING';
    if (up == 'DEBIT' || up == 'DEBIT_CARD') return 'DEBIT_CARD';
    if (up == 'NEFT' || up == 'RTGS' || up == 'NEFT_RTGS') return 'NEFT_RTGS';
    return up;
  }

  Future<void> _handlePayment() async {
    final norm = _normMethod(_selectedMethod);
    if (norm == 'UPI' && !_upiController.text.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid UPI ID (e.g. user@bank)'), backgroundColor: AppColors.stockRed),
      );
      return;
    }

    if (norm == 'DEBIT_CARD') {
      final digits = _cardNumberController.text.replaceAll(RegExp(r'\D'), '');
      final expiry = _cardExpiryController.text.trim();
      final cvv = _cardCvvController.text.trim();
      final holder = _cardHolderController.text.trim();
      final expiryMatch = RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(expiry);

      String? cardErr;
      if (digits.length < 16) {
        cardErr = 'Please enter a valid 16-digit Debit Card number';
      } else if (!expiryMatch) {
        cardErr = 'Please enter a valid Expiry Date (MM/YY)';
      } else if (cvv.length < 3) {
        cardErr = 'Please enter a valid CVV';
      } else if (holder.isEmpty) {
        cardErr = 'Please enter Cardholder Name';
      }

      if (cardErr != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(cardErr), backgroundColor: AppColors.stockRed),
        );
        return;
      }
    }

    setState(() => _isSubmitting = true);

    try {
      final req = ProceedPaymentRequest(
        paymentMethod: _selectedMethod,
        upiId: norm == 'UPI' ? _upiController.text.trim() : null,
        bankName: _selectedBankName,
      );

      final resp = await MobileEscrowApiService.instance.proceedPayment(targetEscrowId, req);
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (resp.success && resp.data != null) {
        _showPaymentSuccessDialog(resp.data!);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Payment processing failed'),
            backgroundColor: AppColors.stockRed,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting payment: $e'), backgroundColor: AppColors.stockRed),
      );
    }
  }

  void _showPaymentSuccessDialog(PaymentConfirmationData receipt) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: const [
            Icon(Icons.check_circle_rounded, color: AppColors.stockGreen, size: 28),
            SizedBox(width: 10),
            Text('Payment Verified', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navyText)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (receipt.paymentId.isNotEmpty) _buildReceiptRow('Payment ID', receipt.paymentId),
            if (receipt.transactionRef.isNotEmpty) _buildReceiptRow('Transaction Ref', receipt.transactionRef),
            if (receipt.amountPaid.isNotEmpty) _buildReceiptRow('Amount Paid', receipt.amountPaid),
            if (receipt.paymentMethod.isNotEmpty) _buildReceiptRow('Method', receipt.paymentMethod),
            if (receipt.paidAt.isNotEmpty) _buildReceiptRow('Date & Time', receipt.paidAt),
            if (receipt.paymentStatus.isNotEmpty) _buildReceiptRow('Status', receipt.paymentStatus),
            const SizedBox(height: 10),
            Text(
              'Escrow successfully funded! Advancing to ${receipt.nextStep}.',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.stockGreen),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx); // Close dialog
              if (receipt.nextStep.toUpperCase() == 'SHARE_LOCK') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => ShareLockStatusScreen(escrowId: targetEscrowId)),
                );
              } else {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => EscrowStatusScreen(escrowId: targetEscrowId)),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.navyText)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Fund Escrow',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.slateBorderLight, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _errorMessage != null && _formData == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _fetchFundForm, child: const Text('Retry')),
                    ],
                  ),
                )
              : _buildFormContent(),
    );
  }

  Widget _buildFormContent() {
    final form = _formData!;
    final normSelected = _normMethod(_selectedMethod);
    final displayEscrowId = form.escrowId.isNotEmpty ? form.escrowId : targetEscrowId;
    final subLineParts = <String>[
      if (form.companyName.isNotEmpty) form.companyName,
      if (form.sharesCount > 0) '${form.sharesCount} shares',
      if (form.pricePerShare.isNotEmpty) '@ ${form.pricePerShare}',
      if (form.platformFee.isNotEmpty) 'Fee: ${form.platformFee}',
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Amount to Fund Card
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorderLight),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text('Amount to Fund', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                Text(
                  form.netPayable,
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: AppColors.primaryBlue),
                ),
                const SizedBox(height: 6),
                Text('Escrow: $displayEscrowId', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                if (subLineParts.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(subLineParts.join(' · '), style: const TextStyle(fontSize: 11.5, color: AppColors.slateGray400)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Payment Methods returned by backend
          const _SectionHeader(title: 'PAYMENT METHOD'),
          const SizedBox(height: 10),
          ...form.availablePaymentMethods.map((m) {
            final norm = _normMethod(m);
            String label = m;
            String sub = '';
            IconData icon = Icons.payment;
            if (norm == 'UPI') {
              label = 'UPI Payment';
              sub = form.defaultUpiId.isNotEmpty ? form.defaultUpiId : 'Google Pay, PhonePe, BHIM';
              icon = Icons.qr_code_2_rounded;
            } else if (norm == 'NET_BANKING') {
              label = 'Net Banking';
              if (form.registeredBanks.isNotEmpty) {
                final first = form.registeredBanks.first;
                sub = first.maskedAccountNumber.isNotEmpty
                    ? '${first.bankName} — ${first.maskedAccountNumber}'
                    : first.bankName;
              } else {
                sub = 'All Major Indian Banks';
              }
              icon = Icons.account_balance_rounded;
            } else if (norm == 'DEBIT_CARD') {
              label = 'Debit Card';
              if (form.registeredBanks.isNotEmpty) {
                final first = form.registeredBanks.first;
                sub = first.maskedAccountNumber.isNotEmpty
                    ? '${first.bankName} ${first.maskedAccountNumber}'
                    : '${first.bankName} Debit Card';
              } else {
                sub = 'Visa, Mastercard, RuPay';
              }
              icon = Icons.credit_card_rounded;
            } else if (norm == 'NEFT_RTGS') {
              label = 'NEFT / RTGS Transfer';
              sub = 'Direct Depository Virtual Escrow Account';
              icon = Icons.sync_alt_rounded;
            }

            final isSel = _normMethod(_selectedMethod) == norm;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => setState(() => _selectedMethod = m),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.stockBlueBg : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSel ? AppColors.primaryBlue : AppColors.slateBorderLight,
                          width: isSel ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(icon, color: isSel ? AppColors.primaryBlue : AppColors.slateGray400, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText)),
                                if (sub.isNotEmpty) Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          Icon(
                            isSel ? Icons.radio_button_checked : Icons.radio_button_off,
                            color: isSel ? AppColors.primaryBlue : AppColors.slateGray400,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (isSel && norm == 'NET_BANKING') ...[
                  _buildNetBankingBankDropdown(form),
                  const SizedBox(height: 12),
                ],
              ],
            );
          }),
          if (normSelected != 'NET_BANKING') const SizedBox(height: 14),

          // Dynamic fields based on method
          if (normSelected == 'UPI') ...[
            const Text('ENTER UPI ID', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _upiController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'yourname@bank',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.slateBorderLight)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.slateBorderLight)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5)),
                prefixIcon: const Icon(Icons.alternate_email, size: 18, color: AppColors.primaryBlue),
              ),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
            ),
            const SizedBox(height: 14),
            _buildUpiQrCard(form, displayEscrowId),
          ] else if (normSelected == 'DEBIT_CARD') ...[
            _buildDebitCardFields(),
          ] else if (normSelected == 'NEFT_RTGS') ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.slateBorderLight),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline, color: AppColors.primaryBlue, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text('NEFT / RTGS transfers are matched automatically via virtual account identifiers within 2 hours.',
                        style: TextStyle(fontSize: 11.5, color: AppColors.navyText)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),

          // Escrow Custody Notice Banner (Figma 6.3)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    (form.termsText.isNotEmpty
                            ? form.termsText
                            : "This amount will be held in Atirath Group's escrow account until share transfer is completed. Funds are not transferable to third parties.")
                        .replaceAll(
                          RegExp(r'Funds will be locked in regulated Atirath', caseSensitive: false),
                          'Shares will be locked in regulated Atirath',
                        ),
                    style: const TextStyle(fontSize: 11.5, height: 1.4, color: Color(0xFF92400E), fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Proceed Button
          ElevatedButton(
            onPressed: _isSubmitting ? null : _handlePayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: _isSubmitting
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text('Proceed to Pay ${form.netPayable}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  InputDecoration _debitFieldDecoration({required String hint, IconData? prefixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.slateGray400),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.slateBorderLight)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.slateBorderLight)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5)),
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: AppColors.primaryBlue) : null,
    );
  }

  Widget _buildDebitCardFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('CARD NUMBER *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: _cardNumberController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(16),
            TextInputFormatter.withFunction((oldValue, newValue) {
              final digits = newValue.text;
              final buf = StringBuffer();
              for (int i = 0; i < digits.length; i++) {
                if (i > 0 && i % 4 == 0) buf.write(' ');
                buf.write(digits[i]);
              }
              final formatted = buf.toString();
              return TextEditingValue(
                text: formatted,
                selection: TextSelection.collapsed(offset: formatted.length),
              );
            }),
          ],
          decoration: _debitFieldDecoration(hint: '1234 5678 9012 3456', prefixIcon: Icons.credit_card_rounded),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText, letterSpacing: 0.6),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('EXPIRY (MM/YY) *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _cardExpiryController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        final digits = newValue.text;
                        final formatted = digits.length > 2
                            ? '${digits.substring(0, 2)}/${digits.substring(2)}'
                            : digits;
                        return TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(offset: formatted.length),
                        );
                      }),
                    ],
                    decoration: _debitFieldDecoration(hint: 'MM/YY'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CVV *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _cardCvvController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    decoration: _debitFieldDecoration(hint: '•••', prefixIcon: Icons.lock_outline_rounded),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text('CARDHOLDER NAME *', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: _cardHolderController,
          textCapitalization: TextCapitalization.words,
          decoration: _debitFieldDecoration(hint: 'Name printed on card', prefixIcon: Icons.person_outline_rounded),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.slateBorderLight),
          ),
          child: Row(
            children: const [
              Icon(Icons.verified_user_outlined, color: AppColors.primaryBlue, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text('Secured via 3D Secure OTP verification on your bank debit card.',
                    style: TextStyle(fontSize: 11.5, color: AppColors.navyText)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNetBankingBankDropdown(FundEscrowFormData form) {
    const defaultNetBankingBanks = <String>[
      'HDFC Bank',
      'State Bank of India',
      'ICICI Bank',
      'Axis Bank',
      'Kotak Mahindra Bank',
      'Punjab National Bank',
      'Bank of Baroda',
      'Canara Bank',
      'IndusInd Bank',
      'Yes Bank',
    ];
    final seen = <String>{};
    final uniqueBanks = <FundEscrowBank>[];
    for (final b in form.registeredBanks) {
      final trimmed = b.bankName.trim();
      if (trimmed.isNotEmpty && seen.add(trimmed.toLowerCase())) {
        uniqueBanks.add(b);
      }
    }
    for (final bank in defaultNetBankingBanks) {
      if (uniqueBanks.length >= 10) break;
      if (seen.add(bank.toLowerCase())) {
        uniqueBanks.add(
          FundEscrowBank(
            bankName: bank,
            maskedAccountNumber: '',
            ifsc: '',
            isPrimary: uniqueBanks.isEmpty,
          ),
        );
      }
    }
    final currentBankName = uniqueBanks.any((b) => b.bankName == _selectedBankName)
        ? _selectedBankName!
        : uniqueBanks.first.bankName;
    final selectedBank = uniqueBanks.firstWhere((b) => b.bankName == currentBankName);
    final hasMeta = selectedBank.maskedAccountNumber.isNotEmpty || selectedBank.ifsc.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('SELECT BANK', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.slateBorderLight),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: currentBankName,
                isExpanded: true,
                dropdownColor: Colors.white,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primaryBlue),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                items: uniqueBanks.map((b) {
                  return DropdownMenuItem<String>(
                    value: b.bankName,
                    child: Row(
                      children: [
                        const Icon(Icons.account_balance, color: AppColors.primaryBlue, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            b.bankName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                          ),
                        ),
                        if (b.isPrimary) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: AppColors.softMintBg, borderRadius: BorderRadius.circular(4)),
                            child: const Text('Primary', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.stockGreen)),
                          ),
                        ],
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedBankName = val);
                  }
                },
              ),
            ),
          ),
          if (hasMeta) ...[
            const SizedBox(height: 6),
            Text(
              [
                if (selectedBank.maskedAccountNumber.isNotEmpty) 'A/C: ${selectedBank.maskedAccountNumber}',
                if (selectedBank.ifsc.isNotEmpty) 'IFSC: ${selectedBank.ifsc}',
              ].join(' · '),
              style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUpiQrCard(FundEscrowFormData form, String displayEscrowId) {
    final enteredUpi = _upiController.text.trim();
    final activeVpa = enteredUpi.isNotEmpty ? enteredUpi : form.defaultUpiId;
    final cleanAmount = form.netPayable.replaceAll(RegExp(r'[^0-9.]'), '');
    final qrPayload = Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: { 
        if (activeVpa.isNotEmpty) 'pa': activeVpa,
        'pn': 'Atirath Escrow',
        if (displayEscrowId.isNotEmpty) 'tr': displayEscrowId,
        if (cleanAmount.isNotEmpty) 'am': cleanAmount,
        'cu': 'INR',
      },
    ).toString();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.stockBlueBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.qr_code_scanner_rounded, color: AppColors.primaryBlue, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'SCAN QR TO PAY VIA UPI',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.navyText, letterSpacing: 0.4),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.stockBlueBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  form.netPayable,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primaryBlue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.slateBorderLight),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: CustomPaint(
              size: const Size(156, 156),
              painter: _UpiQrPainter(data: qrPayload),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Scan using Google Pay, PhonePe, Paytm or BHIM',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.navyText),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 3),
          Text(
            [
              if (displayEscrowId.isNotEmpty) 'Ref: $displayEscrowId',
              if (activeVpa.isNotEmpty) 'UPI: $activeVpa',
            ].join(' · '),
            style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _UpiQrPainter extends CustomPainter {
  final String data;

  const _UpiQrPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    const gridCount = 21;
    final cellSize = size.width / gridCount;
    final darkPaint = Paint()..color = AppColors.navyText;
    final bgPaint = Paint()..color = Colors.white;

    canvas.drawRect(Offset.zero & size, bgPaint);

    void drawFinder(int startRow, int startCol) {
      for (int r = 0; r < 7; r++) {
        for (int c = 0; c < 7; c++) {
          final isBorder = r == 0 || r == 6 || c == 0 || c == 6;
          final isCenter = r >= 2 && r <= 4 && c >= 2 && c <= 4;
          if (isBorder || isCenter) {
            canvas.drawRect(
              Rect.fromLTWH((startCol + c) * cellSize, (startRow + r) * cellSize, cellSize, cellSize),
              darkPaint,
            );
          }
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, gridCount - 7);
    drawFinder(gridCount - 7, 0);

    // Deterministic data modules derived from the UPI payload string
    int hash = 2166136261;
    for (final code in data.codeUnits) {
      hash ^= code;
      hash = (hash * 16777619) & 0x7fffffff;
    }

    bool inFinderOrSeparator(int r, int c) {
      if (r < 8 && c < 8) return true;
      if (r < 8 && c >= gridCount - 8) return true;
      if (r >= gridCount - 8 && c < 8) return true;
      return false;
    }

    for (int r = 0; r < gridCount; r++) {
      for (int c = 0; c < gridCount; c++) {
        if (inFinderOrSeparator(r, c)) continue;
        // Timing lines on row 6 and col 6
        if (r == 6 || c == 6) {
          if ((r + c).isEven) {
            canvas.drawRect(
              Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize),
              darkPaint,
            );
          }
          continue;
        }
        final seed = (hash ^ (r * 31 + c * 17) ^ ((r + 3) * (c + 5) * 13)) & 0x7fffffff;
        if (seed % 5 < 2) {
          canvas.drawRect(
            Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _UpiQrPainter oldDelegate) => oldDelegate.data != data;
}

// =============================================================================
// SCREEN 17 — SHARE LOCK STATUS (Module 5)
// Endpoint: GET /escrow/mobile/{escrowId}/share-lock-status
// =============================================================================
class ShareLockStatusScreen extends StatefulWidget {
  final String escrowId;
  final EscrowTransaction? transaction;

  const ShareLockStatusScreen({
    super.key,
    this.escrowId = '',
    this.transaction,
  });

  @override
  State<ShareLockStatusScreen> createState() => _ShareLockStatusScreenState();
}

class _ShareLockStatusScreenState extends State<ShareLockStatusScreen> {
  ShareLockStatusData? _lockData;
  bool _isLoading = true;
  String? _errorMessage;

  String get targetEscrowId => widget.transaction?.id ?? widget.escrowId;

  @override
  void initState() {
    super.initState();
    _fetchShareLockStatus();
  }

  Future<void> _fetchShareLockStatus() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final resp = await MobileEscrowApiService.instance.getShareLockStatus(targetEscrowId);
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _lockData = resp.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to retrieve share lock status';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Network error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Share Lock Status',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primaryBlue),
            tooltip: 'Refresh',
            onPressed: _fetchShareLockStatus,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.slateBorderLight, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _errorMessage != null && _lockData == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _fetchShareLockStatus, child: const Text('Retry')),
                    ],
                  ),
                )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final d = _lockData!;
    final targetEscrow = d.escrowId.isNotEmpty ? d.escrowId : targetEscrowId;
    final detailRows = <MapEntry<String, String>>[
      if (targetEscrow.isNotEmpty) MapEntry('Escrow ID', targetEscrow),
      if (d.depositoryRefNumber.isNotEmpty) MapEntry('Lock Reference', d.depositoryRefNumber),
      if (d.companyName.isNotEmpty) MapEntry('Company', d.companyName),
      MapEntry('Shares Locked', '${d.sharesCount}'),
      if (d.sellerName.isNotEmpty) MapEntry('Locked From', d.sellerName),
      if (d.lockedFor.isNotEmpty) MapEntry('Locked For', d.lockedFor),
      if (d.depository.isNotEmpty) MapEntry('Depository', d.depository),
      if (d.lockInitiated.isNotEmpty) MapEntry('Lock Initiated', d.lockInitiated),
      if (d.lockedAt.isNotEmpty) MapEntry('Lock Confirmed', d.lockedAt),
      if (d.lockExpiry.isNotEmpty) MapEntry('Transfer Window', d.lockExpiry),
      MapEntry('Verification', d.isLocked ? 'Yes (Verified)' : 'Pending'),
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Center Lock Icon Card
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorderLight),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: d.isLocked ? AppColors.softMintBg : const Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: d.isLocked ? AppColors.stockGreen.withValues(alpha: 0.3) : const Color(0xFFFDE68A),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    d.isLocked ? Icons.lock_rounded : Icons.lock_clock_rounded,
                    color: d.isLocked ? AppColors.stockGreen : const Color(0xFFD97706),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                _StatusPill(status: d.lockStatus, label: d.lockStatusBadge),
                const SizedBox(height: 10),
                Text(
                  '${d.sharesCount} ${d.companyName} Shares',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  d.sellerName.isNotEmpty
                      ? "Locked from ${d.sellerName}'s account"
                      : 'Pledged with Depository (${d.depository})',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Lock Details Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('LOCK DETAILS',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 0.5)),
                const SizedBox(height: 12),
                ...List.generate(detailRows.length, (i) {
                  final row = detailRows[i];
                  return _buildRow(row.key, row.value, isLast: i == detailRows.length - 1);
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Lock Info Notice Banner (Figma 6.5)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.stockBlueBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.primaryBlue, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    d.infoNotice.isNotEmpty
                        ? d.infoNotice
                        : 'Shares are locked and reserved for your purchase. Admin will initiate the transfer shortly.',
                    style: const TextStyle(fontSize: 11.5, height: 1.4, color: AppColors.navyText),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Proceed to Transfer Button
          ElevatedButton(
            onPressed: d.canProceedToTransfer
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ShareTransferScreen(escrowId: targetEscrow)),
                    );
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFDDD6FE),
              disabledForegroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: Text(
              d.canProceedToTransfer ? 'Proceed to Transfer' : 'Awaiting Depository Pledge Confirmation',
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7.5),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.slateBorderLight, width: 0.8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navyText),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// SCREEN 18 — SHARE TRANSFER DETAILS (Module 5)
// Endpoint: GET /escrow/mobile/{escrowId}/share-transfer-details
// =============================================================================
class ShareTransferScreen extends StatefulWidget {
  final String escrowId;
  final EscrowTransaction? transaction;

  const ShareTransferScreen({
    super.key,
    this.escrowId = '',
    this.transaction,
  });

  @override
  State<ShareTransferScreen> createState() => _ShareTransferScreenState();
}

class _ShareTransferScreenState extends State<ShareTransferScreen> {
  ShareTransferDetailsData? _transferDetails;
  bool _isLoading = true;
  String? _errorMessage;

  String get targetEscrowId => widget.transaction?.id ?? widget.escrowId;

  @override
  void initState() {
    super.initState();
    _fetchTransferDetails();
  }

  Future<void> _fetchTransferDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final resp = await MobileEscrowApiService.instance.getShareTransferDetails(targetEscrowId);
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _transferDetails = resp.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to retrieve share transfer details';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Network error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Share Transfer',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primaryBlue),
            tooltip: 'Refresh',
            onPressed: _fetchTransferDetails,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.slateBorderLight, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _errorMessage != null && _transferDetails == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _fetchTransferDetails, child: const Text('Retry')),
                    ],
                  ),
                )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final t = _transferDetails!;
    final targetEscrow = t.escrowId.isNotEmpty ? t.escrowId : targetEscrowId;
    final fromLabel = t.fromDemat.isNotEmpty ? '${t.fromSellerName} (${t.fromDemat})' : t.fromSellerName;
    final toLabel = t.toDemat.isNotEmpty ? '${t.toBuyerName} (${t.toDemat})' : t.toBuyerName;
    final summaryRows = <MapEntry<String, String>>[
      if (t.transferReference.isNotEmpty) MapEntry('Transfer ID', t.transferReference),
      MapEntry('Shares', '${t.sharesCount} ${t.companyName}'),
      if (t.totalValueFormatted.isNotEmpty) MapEntry('Value', t.totalValueFormatted),
      if (fromLabel.isNotEmpty) MapEntry('From', fromLabel),
      if (toLabel.isNotEmpty) MapEntry('To', toLabel),
      if (t.transferredAt.isNotEmpty) MapEntry('Transfer Date', t.transferredAt),
      if (t.transferMode.isNotEmpty) MapEntry('Settlement Mode', t.transferMode),
      if (t.depositoryStatus.isNotEmpty) MapEntry('Depository Status', t.depositoryStatus),
    ];

    final fromCountLine = (t.fromSharesBefore != null && t.fromSharesAfter != null)
        ? '${t.fromSharesBefore} → ${t.fromSharesAfter} shares'
        : (t.fromDemat.isNotEmpty ? t.fromDemat : '');
    final toCountLine = (t.toSharesBefore != null && t.toSharesAfter != null)
        ? '${t.toSharesBefore} → ${t.toSharesAfter} shares'
        : (t.toDemat.isNotEmpty ? t.toDemat : '');

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Transfer Initiated Banner (Figma 6.6)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFDDD6FE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TRANSFER INITIATED',
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFF7C3AED), letterSpacing: 0.6)),
                const SizedBox(height: 4),
                Text('${t.sharesCount} ${t.companyName} Shares',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText)),
                const SizedBox(height: 2),
                Text(
                  t.totalValueFormatted.isNotEmpty
                      ? '${t.totalValueFormatted} total transfer value'
                      : 'Depository Status: ${t.depositoryStatus}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Transfer Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TRANSFER SUMMARY',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 0.5)),
                const SizedBox(height: 12),
                ...List.generate(summaryRows.length, (i) {
                  final row = summaryRows[i];
                  return _buildRow(row.key, row.value, isLast: i == summaryRows.length - 1);
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // From -> To Ledger Comparison Cards (Figma 6.6)
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.slateBorderLight),
                  ),
                  child: Column(
                    children: [
                      const Text('FROM', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        t.fromSellerName,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (fromCountLine.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          fromCountLine,
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.arrow_forward_rounded, color: Color(0xFF7C3AED), size: 22),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.softMintBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.stockGreen.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      const Text('TO', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.greenDark)),
                      const SizedBox(height: 4),
                      Text(
                        t.toBuyerName,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (toCountLine.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          toCountLine,
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Confirm Transfer Button (Figma 6.6 -> 6.7)
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TransferStatusScreen(escrowId: targetEscrow)),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text('Confirm Transfer', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7.5),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.slateBorderLight, width: 0.8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navyText),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// SCREEN 18 ADDITIONAL — TRANSFER STATUS LIFECYCLE (Module 5)
// Endpoint: GET /escrow/mobile/{escrowId}/transfer-status
// =============================================================================
class TransferStatusScreen extends StatefulWidget {
  final String escrowId;
  const TransferStatusScreen({super.key, this.escrowId = ''});

  @override
  State<TransferStatusScreen> createState() => _TransferStatusScreenState();
}

class _TransferStatusScreenState extends State<TransferStatusScreen> {
  TransferStatusData? _statusData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchTransferStatus();
  }

  Future<void> _fetchTransferStatus() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final resp = await MobileEscrowApiService.instance.getTransferStatus(widget.escrowId);
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _statusData = resp.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to retrieve transfer status';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Network error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Transfer Lifecycle Status',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: AppColors.primaryBlue), onPressed: _fetchTransferStatus),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.slateBorderLight, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _errorMessage != null && _statusData == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _fetchTransferStatus, child: const Text('Retry')),
                    ],
                  ),
                )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final s = _statusData!;
    final targetEscrow = s.escrowId.isNotEmpty ? s.escrowId : widget.escrowId;
    final steps = s.lifecycleSteps.isNotEmpty
        ? s.lifecycleSteps
        : [
            EscrowTimelineStep(
              stepNumber: 1,
              title: 'Transfer Requested',
              subtitle: 'DIS slip generated & signed',
              timestamp: s.updatedTimestamp ?? '',
              state: 'COMPLETED',
            ),
            EscrowTimelineStep(
              stepNumber: 2,
              title: 'Depository Verification',
              subtitle: 'CDSL/NSDL verifying pledge',
              timestamp: '',
              state: s.isCompleted ? 'COMPLETED' : 'CURRENT',
            ),
            EscrowTimelineStep(
              stepNumber: 3,
              title: 'Completed',
              subtitle: 'Shares credited to Buyer Demat',
              timestamp: '',
              state: s.isCompleted ? 'COMPLETED' : 'UPCOMING',
            ),
          ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorderLight),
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
                            'Escrow: $targetEscrow',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          if (s.transferId.isNotEmpty)
                            Text(
                              'Transfer: ${s.transferId}',
                              style: const TextStyle(fontSize: 11, color: AppColors.slateGray400),
                            ),
                        ],
                      ),
                    ),
                    _StatusPill(status: s.status, label: s.currentStage),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('TRANSFER LIFECYCLE',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 0.5)),
                const Divider(height: 20, color: AppColors.slateBorderLight),
                ...steps.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final step = entry.value;
                  final isLast = idx == steps.length - 1;
                  final isDone = step.isCompleted;
                  final isCurr = step.isCurrent;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: isDone
                                  ? AppColors.stockGreen
                                  : isCurr
                                      ? AppColors.primaryBlue
                                      : Colors.white,
                              shape: BoxShape.circle,
                              border: isDone || isCurr ? null : Border.all(color: AppColors.slateBorderLight, width: 1.5),
                            ),
                            child: Center(
                              child: isDone
                                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                                  : Text(
                                      '${step.stepNumber > 0 ? step.stepNumber : idx + 1}',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: isCurr ? Colors.white : AppColors.textSecondary,
                                      ),
                                    ),
                            ),
                          ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 32,
                              color: isDone ? AppColors.stockGreen.withValues(alpha: 0.4) : AppColors.slateBorderLight,
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2, bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      step.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: isDone || isCurr ? FontWeight.w800 : FontWeight.w600,
                                        color: isCurr ? AppColors.primaryBlue : (isDone ? AppColors.navyText : AppColors.textSecondary),
                                      ),
                                    ),
                                  ),
                                  if (step.timestamp.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      step.timestamp,
                                      style: const TextStyle(fontSize: 10.5, color: AppColors.slateGray400),
                                    ),
                                  ],
                                ],
                              ),
                              if (step.subtitle.isNotEmpty)
                                Text(step.subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),

          if (s.message != null && s.message!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.hourglass_top_rounded, color: Color(0xFFD97706), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.message!,
                      style: const TextStyle(fontSize: 11.5, height: 1.4, color: Color(0xFF92400E), fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SettlementDetailsScreen(escrowId: targetEscrow)),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.stockGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('Settlement', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.slateBorderLight),
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navyText)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// =============================================================================
// SCREEN 19 — SETTLEMENT DETAILS (Module 5)
// Endpoints: GET /escrow/mobile/{escrowId}/settlement-screen
//            GET /escrow/mobile/{escrowId}/settlement-completed
// =============================================================================
class SettlementDetailsScreen extends StatefulWidget {
  final String escrowId;
  final String? settlementId;

  const SettlementDetailsScreen({
    super.key,
    this.escrowId = '',
    this.settlementId,
  });

  @override
  State<SettlementDetailsScreen> createState() => _SettlementDetailsScreenState();
}

class _SettlementDetailsScreenState extends State<SettlementDetailsScreen> {
  SettlementDetailsData? _settlement;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchSettlementDetails();
  }

  Future<void> _fetchSettlementDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final resp = await MobileEscrowApiService.instance.getSettlementDetails(widget.escrowId);
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _settlement = resp.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to retrieve settlement details';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Network error: $e';
        _isLoading = false;
      });
    }
  }

  void _downloadCertificate(String relativeUrl) {
    final fullUrl = ApiConfig.baseUrl + (relativeUrl.startsWith('/') ? relativeUrl : '/$relativeUrl');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Downloading Settlement Certificate from $fullUrl'),
        backgroundColor: AppColors.stockGreen,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settlement Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: AppColors.primaryBlue), onPressed: _fetchSettlementDetails),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.slateBorderLight, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _errorMessage != null && _settlement == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _fetchSettlementDetails, child: const Text('Retry')),
                    ],
                  ),
                )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final s = _settlement!;
    final targetEscrow = s.escrowId.isNotEmpty ? s.escrowId : widget.escrowId;
    final breakdownRows = <MapEntry<String, String>>[
      if (s.settlementId.isNotEmpty) MapEntry('Settlement ID', s.settlementId),
      if (targetEscrow.isNotEmpty) MapEntry('Escrow ID', targetEscrow),
      if (s.tradeId.isNotEmpty) MapEntry('Trade ID', s.tradeId),
      if (s.totalSettlementAmount.isNotEmpty) MapEntry('Total Settlement Amount', s.totalSettlementAmount),
      if (s.sellerDisbursedAmount.isNotEmpty) MapEntry('Seller Disbursed', s.sellerDisbursedAmount),
      if (s.dematCreditStatus.isNotEmpty) MapEntry('Demat Credit Status', s.dematCreditStatus),
      if (s.buyerDematId.isNotEmpty) MapEntry('Buyer Demat ID', s.buyerDematId),
      if (s.sellerBankRef.isNotEmpty) MapEntry('Bank Reference', s.sellerBankRef),
      if (s.settledAt.isNotEmpty) MapEntry('Settled Date & Time', s.settledAt),
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Settlement Success Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.softMintBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.stockGreen.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_rounded, color: AppColors.stockGreen, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.statusBadge,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.greenDark)),
                      const SizedBox(height: 2),
                      Text('${s.companyName} Settled',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navyText)),
                      if (s.sharesCount > 0 || s.settledAt.isNotEmpty)
                        Text(
                          [
                            if (s.sharesCount > 0) '${s.sharesCount} shares transferred',
                            if (s.settledAt.isNotEmpty) 'on ${s.settledAt}',
                          ].join(' '),
                          style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Settlement Details Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('SETTLEMENT BREAKDOWN',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 0.5)),
                const SizedBox(height: 12),
                ...List.generate(breakdownRows.length, (i) {
                  final row = breakdownRows[i];
                  return _buildRow(row.key, row.value, isLast: i == breakdownRows.length - 1);
                }),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Certificate Download Button
          if (s.certificateDownloadUrl.isNotEmpty) ...[
            OutlinedButton.icon(
              onPressed: () => _downloadCertificate(s.certificateDownloadUrl),
              icon: const Icon(Icons.download_rounded, color: AppColors.primaryBlue),
              label: const Text('Download Settlement Certificate',
                  style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primaryBlue),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
          ],

          // View Final Receipt
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettlementConfirmationScreen(
                    escrowId: targetEscrow,
                    settlementId: s.settlementId,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.stockGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('View Settlement Confirmation Receipt', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7.5),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.slateBorderLight, width: 0.8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navyText),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// SCREEN 20 — ESCROW STATUS SCREEN (Module 5)
// Endpoint: GET /escrow/mobile/{escrowId}/status
// =============================================================================
class EscrowStatusScreen extends StatefulWidget {
  final String escrowId;
  const EscrowStatusScreen({super.key, this.escrowId = ''});

  @override
  State<EscrowStatusScreen> createState() => _EscrowStatusScreenState();
}

class _EscrowStatusScreenState extends State<EscrowStatusScreen> {
  EscrowStatusData? _statusData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchStatus();
  }

  Future<void> _fetchStatus() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final resp = await MobileEscrowApiService.instance.getEscrowStatus(widget.escrowId);
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _statusData = resp.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to retrieve escrow status';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Network error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Escrow Status',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: AppColors.primaryBlue), onPressed: _fetchStatus),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.slateBorderLight, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _errorMessage != null && _statusData == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _fetchStatus, child: const Text('Retry')),
                    ],
                  ),
                )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final s = _statusData!;
    final targetEscrow = s.escrowId.isNotEmpty ? s.escrowId : widget.escrowId;
    final subTitle = [
      if (s.companyName.isNotEmpty) s.companyName,
      if (s.sharesCount > 0) '${s.sharesCount} shares',
    ].join(' — ');

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Prominent Status Card (Figma 6.4)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.stockBlueBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.stockBlueBorder),
            ),
            child: Column(
              children: [
                _StatusPill(status: s.status, label: s.statusBadge),
                const SizedBox(height: 10),
                Text(
                  s.amountFormatted,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.primaryBlue),
                ),
                const SizedBox(height: 4),
                Text(
                  subTitle.isNotEmpty ? subTitle : targetEscrow,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navyText),
                ),
                if (subTitle.isNotEmpty && targetEscrow.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(targetEscrow, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                ],
                if (s.lastUpdated.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text('Last Updated: ${s.lastUpdated}',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Status History Timeline (Figma 6.4)
          const _SectionHeader(title: 'STATUS HISTORY'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorderLight),
            ),
            child: Column(
              children: s.timeline.asMap().entries.map((entry) {
                final idx = entry.key;
                final step = entry.value;
                final isLast = idx == s.timeline.length - 1;
                final isDone = step.isCompleted;
                final isCurr = step.isCurrent;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: isDone
                                ? AppColors.stockGreen
                                : isCurr
                                    ? AppColors.primaryBlue
                                    : Colors.white,
                            shape: BoxShape.circle,
                            border: isDone || isCurr ? null : Border.all(color: AppColors.slateBorderLight, width: 1.5),
                          ),
                          child: Center(
                            child: isDone && !isCurr
                                ? const Icon(Icons.check, size: 13, color: Colors.white)
                                : Text(
                                    '${step.stepNumber > 0 ? step.stepNumber : idx + 1}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: (isDone || isCurr) ? Colors.white : AppColors.textSecondary,
                                    ),
                                  ),
                          ),
                        ),
                        if (!isLast)
                          Container(
                            width: 2,
                            height: 28,
                            color: (isDone && !isCurr) ? AppColors.stockGreen.withValues(alpha: 0.4) : AppColors.slateBorderLight,
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2, bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    step.title,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isDone || isCurr ? FontWeight.w800 : FontWeight.w600,
                                      color: isCurr
                                          ? AppColors.primaryBlue
                                          : (isDone ? AppColors.navyText : AppColors.textSecondary),
                                    ),
                                  ),
                                ),
                                if (step.timestamp.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Text(step.timestamp, style: const TextStyle(fontSize: 10.5, color: AppColors.slateGray400)),
                                ],
                              ],
                            ),
                            if (step.subtitle.isNotEmpty)
                              Text(step.subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),

          if (s.canProceedToShareLock && targetEscrow.isNotEmpty) ...[
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ShareLockStatusScreen(escrowId: targetEscrow)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text('Continue to Share Lock', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// =============================================================================
// SCREEN 21 — ESCROW STATUS DETAILED VIEW (Module 5)
// Endpoint: GET /escrow/mobile/{escrowId}/status-view
// =============================================================================
class EscrowStatusViewScreen extends StatefulWidget {
  final String escrowId;
  const EscrowStatusViewScreen({super.key, this.escrowId = ''});

  @override
  State<EscrowStatusViewScreen> createState() => _EscrowStatusViewScreenState();
}

class _EscrowStatusViewScreenState extends State<EscrowStatusViewScreen> {
  EscrowStatusViewData? _viewData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchStatusView();
  }

  Future<void> _fetchStatusView() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final resp = await MobileEscrowApiService.instance.getEscrowStatusView(widget.escrowId);
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _viewData = resp.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to retrieve detailed status view';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Network error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Escrow Status Breakdown',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: AppColors.primaryBlue), onPressed: _fetchStatusView),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.slateBorderLight, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _errorMessage != null && _viewData == null
              ? Center(child: Text(_errorMessage!))
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final v = _viewData!;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TRANSACTION IDENTIFIERS & DEMAT',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 0.5)),
                const SizedBox(height: 12),
                _buildRow('Escrow ID', v.escrowId),
                _buildRow('Company', v.companyName),
                _buildRow('Shares Count', '${v.sharesCount} shares'),
                _buildRow('Escrow Amount', v.amountFormatted),
                _buildRow('Applicable Fee', v.feeFormatted),
                _buildRow('Buyer Name', v.buyerName),
                _buildRow('Buyer Demat', v.buyerDemat),
                _buildRow('Seller Name', v.sellerName),
                _buildRow('Seller Demat', v.sellerDemat),
                _buildRow('Escrow Account Ref', v.escrowAccountRef),
                _buildRow('Depository Pledge Ref', v.depositoryPledgeRef),
                _buildRow('Agreement Date', v.agreementDate),
                _buildRow('Settlement Target', v.settlementTargetDate),
                _buildRow('Status', v.statusBadge, isLast: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7.5),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.slateBorderLight, width: 0.8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navyText),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// SCREEN 22 — SETTLEMENT CONFIRMATION (Module 5)
// Endpoints: GET /escrow/mobile/{escrowId}/settlement-confirmation
//            GET /escrow/mobile/settlement/confirmation?settlementId={settlementId}
// =============================================================================
class SettlementConfirmationScreen extends StatefulWidget {
  final String escrowId;
  final String? settlementId;

  const SettlementConfirmationScreen({
    super.key,
    this.escrowId = '',
    this.settlementId,
  });

  @override
  State<SettlementConfirmationScreen> createState() => _SettlementConfirmationScreenState();
}

class _SettlementConfirmationScreenState extends State<SettlementConfirmationScreen> {
  SettlementDetailsData? _confirmation;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchConfirmation();
  }

  Future<void> _fetchConfirmation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final resp = await MobileEscrowApiService.instance.getSettlementConfirmation(
        widget.escrowId,
        settlementId: widget.settlementId,
      );
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _confirmation = resp.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to retrieve settlement confirmation';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Network error: $e';
        _isLoading = false;
      });
    }
  }

  void _downloadCertificate(String relativeUrl) {
    final fullUrl = ApiConfig.baseUrl + (relativeUrl.startsWith('/') ? relativeUrl : '/$relativeUrl');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Downloading Settlement Certificate from $fullUrl'),
        backgroundColor: AppColors.stockGreen,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.navyText),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settlement Confirmation',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navyText),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.slateBorderLight, height: 1),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : _errorMessage != null && _confirmation == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _fetchConfirmation, child: const Text('Retry')),
                    ],
                  ),
                )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final c = _confirmation!;
    final targetEscrow = c.escrowId.isNotEmpty ? c.escrowId : widget.escrowId;
    final summaryRows = <MapEntry<String, String>>[
      if (c.settlementId.isNotEmpty) MapEntry('Settlement ID', c.settlementId),
      if (c.tradeId.isNotEmpty) MapEntry('Trade ID', c.tradeId),
      if (targetEscrow.isNotEmpty) MapEntry('Escrow ID', targetEscrow),
      if (c.companyName.isNotEmpty)
        MapEntry(
          'Company',
          c.sharesCount > 0 ? '${c.companyName} — ${c.sharesCount} shares' : c.companyName,
        ),
      if (c.totalSettlementAmount.isNotEmpty) MapEntry('Settlement Amount', c.totalSettlementAmount),
      if (c.sellerDisbursedAmount.isNotEmpty) MapEntry('Payment Status', c.sellerDisbursedAmount),
      if (c.dematCreditStatus.isNotEmpty) MapEntry('Share Transfer', c.dematCreditStatus),
      if (c.buyerDematId.isNotEmpty) MapEntry('Buyer Demat ID', c.buyerDematId),
      if (c.sellerBankRef.isNotEmpty) MapEntry('Reference No', c.sellerBankRef),
      if (c.settledAt.isNotEmpty) MapEntry('Settlement Date', c.settledAt),
      if (c.statusBadge.isNotEmpty) MapEntry('Status', c.statusBadge),
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Double green circle checkmark
          Center(
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.softMintBg,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.stockGreen.withValues(alpha: 0.3), width: 2),
              ),
              child: Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: AppColors.stockGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 36),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            c.celebrationTitle.isNotEmpty ? c.celebrationTitle : 'Settlement Complete!',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.navyText),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            c.celebrationSubtitle.isNotEmpty
                ? c.celebrationSubtitle
                : 'Trade fully settled. Shares have been transferred and payment released.',
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Settlement Summary Card (Figma 6.8)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slateBorderLight),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('SETTLEMENT SUMMARY',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary, letterSpacing: 0.5)),
                const SizedBox(height: 10),
                ...List.generate(summaryRows.length, (i) {
                  final row = summaryRows[i];
                  return _buildReceiptRow(row.key, row.value, isLast: i == summaryRows.length - 1);
                }),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Download Certificate
          if (c.certificateDownloadUrl.isNotEmpty) ...[
            OutlinedButton.icon(
              onPressed: () => _downloadCertificate(c.certificateDownloadUrl),
              icon: const Icon(Icons.download_rounded, color: AppColors.primaryBlue),
              label: const Text('Download Settlement Certificate',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.primaryBlue)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primaryBlue),
                padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // View Updated Portfolio (Figma 6.8)
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const MainNavigationShell(initialIndex: 3)),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text('View Updated Portfolio', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 10),

          // Back to Dashboard / Home (Figma 6.8)
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.slateBorderLight),
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Back to Home', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.navyText)),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7.5),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.slateBorderLight, width: 0.8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navyText),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// HELPER COMPONENTS
// =============================================================================
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: AppColors.textSecondary,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  final String label;

  const _StatusPill({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    final s = status.toUpperCase();

    if (s.contains('SETTLED') || s.contains('COMPLETED') || s.contains('LOCKED') || s.contains('CREDITED')) {
      bg = AppColors.softMintBg;
      fg = AppColors.stockGreen;
    } else if (s.contains('ESCROW') || s.contains('PENDING') || s.contains('FUNDS_RECEIVED') || s.contains('WAITING')) {
      bg = const Color(0xFFFEF3C7);
      fg = const Color(0xFFD97706);
    } else if (s.contains('TRANSFER') || s.contains('PROCESSING')) {
      bg = const Color(0xFFF5F3FF);
      fg = const Color(0xFF7C3AED);
    } else {
      bg = const Color(0xFFF1F5F9);
      fg = AppColors.navyText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: fg, letterSpacing: 0.2),
      ),
    );
  }
}

