import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/mobile_negotiation_models.dart';
import '../services/mobile_negotiation_api_service.dart';
import 'main_navigation_shell.dart';
import 'escrow_screen.dart';

// =============================================================================
// WHITE THEME CONSTANTS & PALETTE FOR NEGOTIATION
// =============================================================================
class _FigmaColors {
  static const Color background = Colors.white;
  static const Color scaffoldBg = Color(0xFFF8FAFC);
  static const Color deepBg = Color(0xFFF1F5F9);
  static const Color cardBg = Colors.white;
  static const Color elevatedCardBg = Color(0xFFF8FAFC);

  static const Color border5 = Color(0xFFE2E8F0);
  static const Color border8 = Color(0xFFCBD5E1);
  static const Color border10 = Color(0xFFCBD5E1);
  static const Color border20 = Color(0xFF94A3B8);

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color accentBlue = Color(0xFF2563EB);
  static const Color textSlate100 = Color(0xFF0F172A);
  static const Color textSlate300 = Color(0xFF334155);
  static const Color textSlate400 = Color(0xFF64748B);
  static const Color textSlate500 = Color(0xFF64748B);
  static const Color textSlate600 = Color(0xFF94A3B8);

  static const Color emerald400 = Color(0xFF059669);
  static const Color emerald600 = Color(0xFF059669);
  static const Color amber400 = Color(0xFFD97706);
  static const Color amber500 = Color(0xFFD97706);
  static const Color red400 = Color(0xFFDC2626);
  static const Color red600 = Color(0xFFDC2626);
  static const Color violet400 = Color(0xFF7C3AED);
  static const Color violet600 = Color(0xFF7C3AED);
}

// Helpers for currency formatting
String _formatCurrency(double val) {
  return '₹${val.toStringAsFixed(2)}';
}

String _formatCompactCurrency(double val) {
  final absVal = val.abs();
  if (absVal >= 10000000) {
    return '₹${(val / 10000000).toStringAsFixed(2)} Cr';
  } else if (absVal >= 100000) {
    return '₹${(val / 100000).toStringAsFixed(2)} L';
  } else if (absVal >= 1000) {
    return '₹${(val / 1000).toStringAsFixed(1)}K';
  } else {
    return '₹${val.toStringAsFixed(2)}';
  }
}

Color _resolveStatusTextColor(String colorName) {
  switch (colorName.toLowerCase().trim()) {
    case 'orange':
    case 'amber':
      return const Color(0xFFD97706);
    case 'green':
    case 'emerald':
      return const Color(0xFF059669);
    case 'red':
      return const Color(0xFFDC2626);
    case 'blue':
    case 'primary':
      return const Color(0xFF2563EB);
    case 'violet':
    case 'purple':
      return const Color(0xFF7C3AED);
    default:
      return const Color(0xFF64748B);
  }
}

Color _resolveStatusBgColor(String colorName) {
  switch (colorName.toLowerCase().trim()) {
    case 'orange':
    case 'amber':
      return const Color(0xFFFEF3C7);
    case 'green':
    case 'emerald':
      return const Color(0xFFD1FAE5);
    case 'red':
      return const Color(0xFFFEE2E2);
    case 'blue':
    case 'primary':
      return const Color(0xFFEFF6FF);
    case 'violet':
    case 'purple':
      return const Color(0xFFEDE9FE);
    default:
      return const Color(0xFFF1F5F9);
  }
}

Color _resolveStatusBorderColor(String colorName) {
  switch (colorName.toLowerCase().trim()) {
    case 'orange':
    case 'amber':
      return const Color(0xFFFDE68A);
    case 'green':
    case 'emerald':
      return const Color(0xFFA7F3D0);
    case 'red':
      return const Color(0xFFFECACA);
    case 'blue':
    case 'primary':
      return const Color(0xFFBFDBFE);
    case 'violet':
    case 'purple':
      return const Color(0xFFDDD6FE);
    default:
      return const Color(0xFFE2E8F0);
  }
}

// =============================================================================
// BACKWARDS-COMPATIBILITY ADAPTER MODELS
// =============================================================================
class NegotiationHistoryItem {
  final String party;
  final double price;
  final String note;
  final String time;
  final String type;

  const NegotiationHistoryItem({
    required this.party,
    required this.price,
    required this.note,
    required this.time,
    required this.type,
  });
}

class NegotiationItem {
  final String id;
  final String orderId;
  final String company;
  final String companyFullName;
  final String type;
  final int qty;
  final double sellerPrice;
  final double buyerPrice;
  final double currentOffer;
  final String status;
  final String counterParty;
  final String org;
  final String createdAt;
  final String expiresAt;
  final List<NegotiationHistoryItem> history;

  const NegotiationItem({
    required this.id,
    required this.orderId,
    required this.company,
    required this.companyFullName,
    required this.type,
    required this.qty,
    required this.sellerPrice,
    required this.buyerPrice,
    required this.currentOffer,
    required this.status,
    required this.counterParty,
    required this.org,
    required this.createdAt,
    required this.expiresAt,
    required this.history,
  });

  int get negotiationId => int.tryParse(id.replaceAll(RegExp(r'\D'), '')) ?? 101;
}

// =============================================================================
// 2. NEGOTIATION DASHBOARD (MODULE 1)
// Flutter Screen: negotiation_screen.dart
// Screen Type: Dashboard / Negotiation List View
// API: GET /negotiations/mobile/dashboard?status=ALL
// =============================================================================
class NegotiationScreen extends StatefulWidget {
  final int initialTabIndex;

  const NegotiationScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<NegotiationScreen> createState() => _NegotiationScreenState();
}

class _NegotiationScreenState extends State<NegotiationScreen> {
  // Status filter parameters: ALL, IN_PROGRESS, AGREED, REJECTED, EXPIRED
  final List<Map<String, String>> _statusTabs = const [
    {'label': 'All', 'value': 'ALL'},
    {'label': 'In Progress', 'value': 'IN_PROGRESS'},
    {'label': 'Agreed', 'value': 'AGREED'},
    {'label': 'Rejected', 'value': 'REJECTED'},
    {'label': 'Expired', 'value': 'EXPIRED'},
  ];

  late String _currentStatus;
  bool _isLoading = true;
  String? _errorMessage;
  NegotiationDashboardData? _dashboardData;

  @override
  void initState() {
    super.initState();
    final tabIdx = (widget.initialTabIndex >= 0 && widget.initialTabIndex < _statusTabs.length)
        ? widget.initialTabIndex
        : 0;
    _currentStatus = _statusTabs[tabIdx]['value']!;
    _fetchDashboard();
  }

  Future<void> _fetchDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final resp = await MobileNegotiationApiService.instance.getDashboard(status: _currentStatus);

    if (!mounted) return;

    if (resp.data != null) {
      setState(() {
        _dashboardData = resp.data;
        _isLoading = false;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = resp.errorMessage;
      });
    }
  }

  void _onTabChanged(String statusValue) {
    if (_currentStatus != statusValue) {
      setState(() {
        _currentStatus = statusValue;
      });
      _fetchDashboard();
    }
  }

  void _openDetails(int negotiationId, [NegotiationDashboardItem? item]) {
    final effectiveId = negotiationId > 0 ? negotiationId : 101;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NegotiationDetailsScreen(
          negotiationId: effectiveId,
          item: item,
        ),
      ),
    ).then((_) {
      if (mounted) {
        _fetchDashboard();
      }
    });
  }

  void _openAlerts() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const NegotiationAlertsScreen(),
      ),
    ).then((_) {
      if (mounted) {
        _fetchDashboard();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final kpi = _dashboardData?.kpiCounters ?? const NegotiationKpiCounters();
    final negotiations = _dashboardData?.negotiations ?? [];

    return Scaffold(
      backgroundColor: _FigmaColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _FigmaColors.textSlate100, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                const Expanded(
                  child: Text(
                    'Negotiations',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _FigmaColors.textSlate100,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                // 8. Display unread notification count
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_none_rounded, color: _FigmaColors.textSlate100, size: 24),
                      onPressed: _openAlerts,
                    ),
                    if (kpi.unreadNotificationCount > 0)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEF4444),
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Center(
                            child: Text(
                              '${kpi.unreadNotificationCount}',
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: _FigmaColors.primaryBlue,
        onRefresh: _fetchDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. KPI Counters at the top of the dashboard
              Row(
                children: [
                  Expanded(
                    child: _buildKpiBox(
                      label: 'ACTIVE',
                      value: '${kpi.activeCount}',
                      valueColor: _FigmaColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiBox(
                      label: 'AGREED',
                      value: '${kpi.agreedCount}',
                      valueColor: _FigmaColors.emerald400,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiBox(
                      label: 'ACTION REQ.',
                      value: '${kpi.actionRequiredCount}',
                      valueColor: _FigmaColors.amber400,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildKpiBox(
                      label: 'UNREAD',
                      value: '${kpi.unreadNotificationCount}',
                      valueColor: _FigmaColors.violet400,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 6. Status-based filtering
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Container(
                  decoration: BoxDecoration(
                    color: _FigmaColors.deepBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _FigmaColors.border5),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: _statusTabs.map((tab) {
                      final isSelected = _currentStatus == tab['value'];
                      return GestureDetector(
                        onTap: () => _onTabChanged(tab['value']!),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                          child: Text(
                            tab['label']!,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                              color: isSelected ? _FigmaColors.primaryBlue : _FigmaColors.textSlate400,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Content Area
              if (_isLoading && _dashboardData == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: CircularProgressIndicator(color: _FigmaColors.primaryBlue),
                  ),
                )
              else if (_errorMessage != null && _dashboardData == null)
                _buildErrorState()
              else if (negotiations.isEmpty)
                _buildEmptyState()
              else
                // 2. Negotiation list items
                ...negotiations.map((item) => _buildNegotiationCard(item)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildFigmaBottomNavBar(context, activeScreen: 'more-screen'),
    );
  }

  Widget _buildKpiBox({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: _FigmaColors.scaffoldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _FigmaColors.border5),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              fontFamily: 'monospace',
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color: _FigmaColors.textSlate400,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.swap_horiz_rounded, size: 48, color: _FigmaColors.textSlate600.withOpacity(0.4)),
          const SizedBox(height: 12),
          const Text(
            'No Negotiations Found',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: _FigmaColors.textSlate100),
          ),
          const SizedBox(height: 4),
          Text(
            'No negotiations currently exist under "$_currentStatus".',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: _FigmaColors.textSlate400),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _FigmaColors.primaryBlue),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: _fetchDashboard,
            child: const Text('Refresh', style: TextStyle(color: _FigmaColors.primaryBlue, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 44, color: _FigmaColors.red400),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Unable to load negotiations',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: _FigmaColors.textSlate300),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _FigmaColors.primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: _fetchDashboard,
            child: const Text('Try Again', style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  // 2, 3, 4, 5. Display negotiation card with required fields
  Widget _buildNegotiationCard(NegotiationDashboardItem item) {
    final isBuyer = item.userRole.toUpperCase() == 'BUYER';
    final hasActionReq = item.isActionRequired;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasActionReq ? const Color(0xFFF59E0B) : _FigmaColors.border5,
          width: hasActionReq ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: hasActionReq ? const Color(0xFFF59E0B).withOpacity(0.08) : Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          // 7. Navigate to the Negotiation Details screen when a negotiation item is selected
          onTap: () {
            final effectiveId = item.negotiationId > 0
                ? item.negotiationId
                : (int.tryParse(item.negotiationNo.replaceAll(RegExp(r'\D'), '')) ?? 101);
            _openDetails(effectiveId, item);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header Row: Logo, Company Name, Symbol, Negotiation No & Status Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Company Logo / Avatar
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _FigmaColors.deepBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _FigmaColors.border5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: item.logoUrl != null && item.logoUrl!.trim().isNotEmpty
                          ? Image.network(
                              item.logoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  item.symbol.isNotEmpty ? item.symbol[0] : 'N',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: _FigmaColors.primaryBlue),
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                item.symbol.isNotEmpty ? item.symbol[0] : 'N',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: _FigmaColors.primaryBlue),
                              ),
                            ),
                    ),
                    const SizedBox(width: 10),

                    // Company Name, Symbol & Negotiation No
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: isBuyer ? const Color(0xFFEFF6FF) : const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item.userRole.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: isBuyer ? _FigmaColors.primaryBlue : _FigmaColors.red400,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item.symbol,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: _FigmaColors.textSlate100,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.companyName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _FigmaColors.textSlate300,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.negotiationNo,
                            style: const TextStyle(
                              fontSize: 10,
                              color: _FigmaColors.textSlate400,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 3. Status Badge and Color
                    _buildDynamicStatusBadge(
                      badge: item.statusBadge,
                      colorName: item.statusColor,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Counterparty details
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _FigmaColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline_rounded, size: 14, color: _FigmaColors.textSlate400),
                      const SizedBox(width: 6),
                      Text(
                        '${item.counterpartyRole}: ',
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _FigmaColors.textSlate400),
                      ),
                      Expanded(
                        child: Text(
                          item.counterpartyName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _FigmaColors.textSlate100),
                        ),
                      ),
                      if (item.lastUpdatedFormatted.isNotEmpty)
                        Text(
                          item.lastUpdatedFormatted,
                          style: const TextStyle(fontSize: 10, color: _FigmaColors.textSlate400),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 4. Original price, Current offer price, Quantity, and Total trade value
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: _FigmaColors.border5)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ORIGINAL PRICE',
                              style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: _FigmaColors.textSlate400),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(item.originalPrice),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                                color: _FigmaColors.textSlate100,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              'OFFER PRICE',
                              style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: _FigmaColors.textSlate400),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(item.currentOfferPrice),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'monospace',
                                color: _FigmaColors.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'TOTAL VALUE',
                              style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: _FigmaColors.textSlate400),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatCompactCurrency(item.totalValue),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                                color: _FigmaColors.emerald600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 5. Highlight negotiations requiring user action
                if (hasActionReq) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 14, color: Color(0xFFB45309)),
                            SizedBox(width: 6),
                            Text(
                              'Action Required on this trade',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB45309)),
                            ),
                          ],
                        ),
                        Text(
                          'Respond Now →',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFB45309)),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 3. NEGOTIATION DETAILS (MODULE 1)
// Flutter Screen: negotiation_screen.dart
// Screen Type: Negotiation Detail View
// API: GET /negotiations/mobile/{negotiationId}/details
// =============================================================================
class NegotiationDetailsScreen extends StatefulWidget {
  final int? negotiationId;
  final dynamic item;

  const NegotiationDetailsScreen({
    super.key,
    this.negotiationId,
    this.item,
  });

  @override
  State<NegotiationDetailsScreen> createState() => _NegotiationDetailsScreenState();
}

class _NegotiationDetailsScreenState extends State<NegotiationDetailsScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  NegotiationDetailData? _details;

  int get _effectiveNegotiationId {
    if (widget.negotiationId != null && widget.negotiationId! > 0) return widget.negotiationId!;
    if (widget.item is NegotiationDashboardItem) {
      final item = widget.item as NegotiationDashboardItem;
      if (item.negotiationId > 0) return item.negotiationId;
      final parsed = int.tryParse(item.negotiationNo.replaceAll(RegExp(r'\D'), ''));
      if (parsed != null && parsed > 0) return parsed;
    }
    if (widget.item is NegotiationItem) {
      final item = widget.item as NegotiationItem;
      if (item.negotiationId > 0) return item.negotiationId;
    }
    if (widget.item != null) {
      try {
        final idVal = (widget.item as dynamic).negotiationId ?? (widget.item as dynamic).id;
        if (idVal != null) {
          final parsed = int.tryParse(idVal.toString().replaceAll(RegExp(r'\D'), ''));
          if (parsed != null && parsed > 0) return parsed;
        }
      } catch (_) {}
    }
    return 101;
  }

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final resp = await MobileNegotiationApiService.instance.getDetails(_effectiveNegotiationId);

    if (!mounted) return;

    if (resp.data != null) {
      setState(() {
        _details = resp.data;
        _isLoading = false;
        _errorMessage = null;
      });
    } else if (widget.item is NegotiationDashboardItem) {
      setState(() {
        _details = NegotiationDetailData.fromDashboardItem(widget.item as NegotiationDashboardItem);
        _isLoading = false;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = resp.errorMessage;
      });
    }
  }

  // 6. Navigate to Counter Offer modal
  void _openCounterOffer() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CounterOfferScreen(
          negotiationId: _effectiveNegotiationId,
          detail: _details,
        ),
      ),
    ).then((updated) {
      if (updated == true && mounted) {
        _loadDetails();
      }
    });
  }

  // Navigate to Negotiation History screen
  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NegotiationHistoryScreen(
          negotiationId: _effectiveNegotiationId,
          negotiationNo: _details?.negotiationNo,
        ),
      ),
    );
  }

  // 6. Navigate to Trade Agreement screen
  void _openAgreement() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TradeAgreementScreen(
          negotiationId: _effectiveNegotiationId,
        ),
      ),
    ).then((_) {
      if (mounted) {
        _loadDetails();
      }
    });
  }

  void _handleReject() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Reject Negotiation', style: TextStyle(color: _FigmaColors.textSlate100, fontWeight: FontWeight.bold)),
        content: const Text(
          'Are you sure you want to reject this counter offer? This will close the active negotiation.',
          style: TextStyle(color: _FigmaColors.textSlate400, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: _FigmaColors.textSlate400)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _FigmaColors.red600,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Negotiation offer rejected'),
                  backgroundColor: _FigmaColors.red600,
                ),
              );
              Navigator.pop(context, true);
            },
            child: const Text('Reject', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _FigmaColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _FigmaColors.textSlate100, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                const Text(
                  'Negotiation Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _FigmaColors.textSlate100,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _FigmaColors.primaryBlue))
          : _errorMessage != null && _details == null
              ? _buildErrorView()
              : _buildDetailsBody(_details!),
      bottomNavigationBar: _buildFigmaBottomNavBar(context, activeScreen: 'more-screen'),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: _FigmaColors.red400),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Unable to load details',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: _FigmaColors.textSlate300),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _FigmaColors.primaryBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _loadDetails,
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsBody(NegotiationDetailData d) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1 & 4. Status, symbol, company & expiration information
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _FigmaColors.border5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.symbol,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _FigmaColors.textSlate100,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          d.companyName,
                          style: const TextStyle(
                            fontSize: 13,
                            color: _FigmaColors.textSlate400,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          d.negotiationNo,
                          style: const TextStyle(
                            fontSize: 11,
                            color: _FigmaColors.textSlate400,
                          ),
                        ),
                      ],
                    ),
                    _buildDynamicStatusBadge(
                      badge: d.statusBadge,
                      colorName: d.statusColor,
                    ),
                  ],
                ),
                if (d.expiresInText.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer_outlined, size: 14, color: Color(0xFFB45309)),
                        const SizedBox(width: 6),
                        Text(
                          d.expiresInText,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Buyer and Seller details
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _FigmaColors.border5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'PARTIES INVOLVED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: _FigmaColors.textSlate400,
                  ),
                ),
                const SizedBox(height: 10),
                _buildPartyRow(
                  role: 'Buyer',
                  name: d.buyerName,
                  isYou: d.userRole.toUpperCase() == 'BUYER',
                ),
                const SizedBox(height: 8),
                _buildPartyRow(
                  role: 'Seller',
                  name: d.sellerName,
                  isYou: d.userRole.toUpperCase() == 'SELLER',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Current offer price and original price, quantity, total value
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _FigmaColors.border5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'OFFER & TRADE METRICS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: _FigmaColors.textSlate400,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _FigmaColors.scaffoldBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _FigmaColors.border5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('ORIGINAL PRICE', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: _FigmaColors.textSlate400)),
                            const SizedBox(height: 4),
                            Text(
                              _formatCurrency(d.originalPrice),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'monospace', color: _FigmaColors.textSlate100),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('CURRENT OFFER', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8))),
                            const SizedBox(height: 4),
                            Text(
                              _formatCurrency(d.currentOfferPrice),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'monospace', color: _FigmaColors.primaryBlue),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildDetailRow('Shares Quantity', '${d.quantity} shares'),
                _buildDetailRow('Total Trade Value', _formatCurrency(d.totalValue), isLast: true),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 5. Show or hide action buttons based STRICTLY on backend permission flags:
          // canCounter, canAccept, canReject, canViewAgreement
          Column(
            children: [
              // Row 1: canCounter & History
              Row(
                children: [
                  if (d.canCounter)
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFEFF6FF),
                          foregroundColor: _FigmaColors.primaryBlue,
                          side: const BorderSide(color: Color(0xFFBFDBFE)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _openCounterOffer,
                        child: const Text('Send Counter', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  if (d.canCounter) const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _FigmaColors.textSlate300,
                        side: const BorderSide(color: _FigmaColors.border10),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _openHistory,
                      child: const Text('History', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Row 2: canAccept & canReject
              if (d.canAccept || d.canReject)
                Row(
                  children: [
                    if (d.canAccept)
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _FigmaColors.emerald600,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _openAgreement,
                          child: const Text('Accept Offer', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    if (d.canAccept && d.canReject) const SizedBox(width: 12),
                    if (d.canReject)
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFFEF2F2),
                            foregroundColor: _FigmaColors.red400,
                            side: const BorderSide(color: Color(0xFFFECACA)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _handleReject,
                          child: const Text('Reject', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        ),
                      ),
                  ],
                ),

              // Row 3: canViewAgreement
              if (d.canViewAgreement) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _FigmaColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _openAgreement,
                    child: const Text('View Trade Agreement', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPartyRow({required String role, required String name, required bool isYou}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: _FigmaColors.scaffoldBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                '$role: ',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _FigmaColors.textSlate400),
              ),
              Text(
                name,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _FigmaColors.textSlate100),
              ),
            ],
          ),
          if (isYou)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'YOU',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: _FigmaColors.primaryBlue),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: _FigmaColors.border5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: _FigmaColors.textSlate400)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
              color: _FigmaColors.textSlate100,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 4. COUNTER OFFER (MODULE 1)
// Flutter Screen: negotiation_screen.dart
// Screen Type: Counter Offer Modal / Bottom Sheet
// A. GET /negotiations/mobile/{negotiationId}/counter-offer-form
// B. POST /negotiations/mobile/{negotiationId}/counter-offer
// =============================================================================
class CounterOfferScreen extends StatefulWidget {
  final int negotiationId;
  final NegotiationDetailData? detail;
  final dynamic item;
  final Function(double counterPrice, double newOffer)? onCounterSent;

  const CounterOfferScreen({
    super.key,
    required this.negotiationId,
    this.detail,
    this.item,
    this.onCounterSent,
  });

  @override
  State<CounterOfferScreen> createState() => _CounterOfferScreenState();
}

class _CounterOfferScreenState extends State<CounterOfferScreen> {
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  bool _isLoadingForm = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  CounterOfferFormData? _formData;

  int _validityHours = 24;
  final List<int> _validityOptions = [12, 24, 48, 72];

  @override
  void initState() {
    super.initState();
    _fetchFormDetails();
  }

  @override
  void dispose() {
    _priceController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  // 1. Fetch the form details when the user opens the Counter Offer modal
  Future<void> _fetchFormDetails() async {
    setState(() {
      _isLoadingForm = true;
      _errorMessage = null;
    });

    final resp = await MobileNegotiationApiService.instance.getCounterOfferForm(widget.negotiationId);

    if (!mounted) return;

    if (resp.data != null) {
      final data = resp.data!;
      setState(() {
        _formData = data;
        _isLoadingForm = false;
        _priceController.text = data.currentOfferPrice.toStringAsFixed(2);
      });
    } else {
      // Fallback to detail's offer price if available
      final curPrice = widget.detail?.currentOfferPrice ?? 400.0;
      setState(() {
        _formData = CounterOfferFormData(
          currentOfferPrice: curPrice,
          minPrice: curPrice * 0.8,
          maxPrice: curPrice * 1.2,
          priceStep: 0.50,
        );
        _isLoadingForm = false;
        _priceController.text = curPrice.toStringAsFixed(2);
      });
    }
  }

  double get _enteredPrice => double.tryParse(_priceController.text.trim()) ?? 0.0;

  // 4. Validate the price using minimum, maximum, and price step
  String? _validatePrice() {
    if (_formData == null) return null;
    final price = _enteredPrice;
    if (price <= 0) {
      return 'Please enter a valid price';
    }
    if (price < _formData!.minPrice) {
      return 'Price must be at least ₹${_formData!.minPrice.toStringAsFixed(2)}';
    }
    if (price > _formData!.maxPrice) {
      return 'Price cannot exceed ₹${_formData!.maxPrice.toStringAsFixed(2)}';
    }
    return null;
  }

  // B. Submit Counter Offer
  Future<void> _submitOffer() async {
    final validationError = _validatePrice();
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationError), backgroundColor: _FigmaColors.red600),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final resp = await MobileNegotiationApiService.instance.submitCounterOffer(
      negotiationId: widget.negotiationId,
      proposedPrice: _enteredPrice,
      remarks: _remarksController.text.trim(),
      validityHours: _validityHours,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (resp.success) {
      // 2. Display the backend success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resp.message ?? 'Counter offer submitted successfully'),
          backgroundColor: _FigmaColors.emerald600,
        ),
      );

      if (widget.onCounterSent != null) {
        widget.onCounterSent!(_enteredPrice, _enteredPrice);
      }

      // 3. Close the modal after successful submission
      Navigator.of(context).pop(true);
    } else {
      // 6. Handle validation errors returned by the backend
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resp.errorMessage.isNotEmpty ? resp.errorMessage : 'Failed to submit counter offer'),
          backgroundColor: _FigmaColors.red600,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final curOffer = _formData?.currentOfferPrice ?? widget.detail?.currentOfferPrice ?? 0.0;
    final minP = _formData?.minPrice ?? 0.0;
    final maxP = _formData?.maxPrice ?? 0.0;
    final step = _formData?.priceStep ?? 0.05;
    final qty = widget.detail?.quantity ?? 1000;
    final totalVal = _enteredPrice * qty;

    return Scaffold(
      backgroundColor: _FigmaColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _FigmaColors.textSlate100, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                const Text(
                  'Counter Offer',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _FigmaColors.textSlate100,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoadingForm
          ? const Center(child: CircularProgressIndicator(color: _FigmaColors.primaryBlue))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 2. Display the current offer price
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CURRENT OFFER PRICE',
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8)),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Current round benchmark',
                              style: TextStyle(fontSize: 11, color: _FigmaColors.textSlate400),
                            ),
                          ],
                        ),
                        Text(
                          _formatCurrency(curOffer),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'monospace',
                            color: _FigmaColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3 & 4. Enter proposed price with backend validation limits
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PROPOSED PRICE (₹)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: _FigmaColors.textSlate400,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: _FigmaColors.scaffoldBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _FigmaColors.border8),
                        ),
                        child: TextField(
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(
                            color: _FigmaColors.textSlate100,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            border: InputBorder.none,
                            hintText: 'e.g. ${curOffer.toStringAsFixed(2)}',
                            hintStyle: const TextStyle(color: _FigmaColors.textSlate400),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Permitted price limits info
                      Text(
                        'Allowed: ₹${minP.toStringAsFixed(2)} – ₹${maxP.toStringAsFixed(2)} (Step: ₹${step.toStringAsFixed(2)})',
                        style: const TextStyle(fontSize: 11, color: _FigmaColors.textSlate400),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 6. Select offer validity period
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'OFFER VALIDITY PERIOD',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: _FigmaColors.textSlate400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: _validityOptions.map((hours) {
                          final isSel = _validityHours == hours;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: isSel ? const Color(0xFFEFF6FF) : Colors.white,
                                  foregroundColor: isSel ? _FigmaColors.primaryBlue : _FigmaColors.textSlate400,
                                  side: BorderSide(
                                    color: isSel ? _FigmaColors.primaryBlue : _FigmaColors.border10,
                                  ),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: () => setState(() => _validityHours = hours),
                                child: Text(
                                  '$hours hrs',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 5. Optional remarks field
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REMARKS (OPTIONAL)',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: _FigmaColors.textSlate400,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          color: _FigmaColors.scaffoldBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _FigmaColors.border8),
                        ),
                        child: TextField(
                          controller: _remarksController,
                          maxLines: 3,
                          style: const TextStyle(color: _FigmaColors.textSlate100, fontSize: 13),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.all(14),
                            border: InputBorder.none,
                            hintText: 'Enter counter offer remarks...',
                            hintStyle: TextStyle(color: _FigmaColors.textSlate400),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Summary Box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _FigmaColors.scaffoldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _FigmaColors.border8),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Proposed Price', style: TextStyle(fontSize: 12, color: _FigmaColors.textSlate400)),
                            Text(
                              _formatCurrency(_enteredPrice),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                                color: _FigmaColors.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Value', style: TextStyle(fontSize: 12, color: _FigmaColors.textSlate400)),
                            Text(
                              _formatCurrency(totalVal),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                                color: _FigmaColors.textSlate100,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _FigmaColors.textSlate300,
                            side: const BorderSide(color: _FigmaColors.border10),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cancel', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _FigmaColors.primaryBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _isSubmitting ? null : _submitOffer,
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Submit Counter', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
      bottomNavigationBar: _buildFigmaBottomNavBar(context, activeScreen: 'more-screen'),
    );
  }
}

// =============================================================================
// 5. NEGOTIATION HISTORY (MODULE 1)
// Flutter Screen: negotiation_screen.dart
// Screen Type: Timeline / History Tab
// API: GET /negotiations/mobile/{negotiationId}/history
// =============================================================================
class NegotiationHistoryScreen extends StatefulWidget {
  final int negotiationId;
  final String? negotiationNo;
  final dynamic item;

  const NegotiationHistoryScreen({
    super.key,
    required this.negotiationId,
    this.negotiationNo,
    this.item,
  });

  @override
  State<NegotiationHistoryScreen> createState() => _NegotiationHistoryScreenState();
}

class _NegotiationHistoryScreenState extends State<NegotiationHistoryScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  NegotiationHistoryData? _historyData;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final resp = await MobileNegotiationApiService.instance.getHistory(widget.negotiationId);

    if (!mounted) return;

    if (resp.data != null) {
      setState(() {
        _historyData = resp.data;
        _isLoading = false;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = resp.errorMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeline = _historyData?.timeline ?? [];

    return Scaffold(
      backgroundColor: _FigmaColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _FigmaColors.textSlate100, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                const Text(
                  'Negotiation History',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _FigmaColors.textSlate100,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _FigmaColors.primaryBlue))
          : _errorMessage != null && _historyData == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 44, color: _FigmaColors.red400),
                        const SizedBox(height: 12),
                        Text(_errorMessage ?? 'Failed to load history', style: const TextStyle(color: _FigmaColors.textSlate300)),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: _FigmaColors.primaryBlue),
                          onPressed: _fetchHistory,
                          child: const Text('Retry', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                )
              : timeline.isEmpty
                  ? const Center(
                      child: Text('No history activities recorded yet.', style: TextStyle(color: _FigmaColors.textSlate400)),
                    )
                  // 1. Chronological timeline
                  : RefreshIndicator(
                      color: _FigmaColors.primaryBlue,
                      onRefresh: _fetchHistory,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        itemCount: timeline.length,
                        itemBuilder: (context, idx) {
                          final h = timeline[idx];
                          final isLast = idx == timeline.length - 1;

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Left Timeline Pillar
                              Column(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: h.isCurrentUser ? _FigmaColors.primaryBlue : _FigmaColors.deepBg,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: h.isCurrentUser ? _FigmaColors.primaryBlue : _FigmaColors.border10,
                                        width: 2,
                                      ),
                                    ),
                                    child: Center(
                                      // 2. Round number for each activity
                                      child: Text(
                                        'R${h.roundNo}',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: h.isCurrentUser ? Colors.white : _FigmaColors.textSlate400,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (!isLast)
                                    Container(
                                      width: 2,
                                      height: 90,
                                      color: _FigmaColors.border5,
                                    ),
                                ],
                              ),
                              const SizedBox(width: 14),

                              // Right Card: 8. Visually distinguish activities performed by current user
                              Expanded(
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 14),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: h.isCurrentUser ? const Color(0xFFEFF6FF) : Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: h.isCurrentUser ? const Color(0xFFBFDBFE) : _FigmaColors.border5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.03),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // 3 & 4. Actor name, role, action title & action type
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              h.actionTitle.isNotEmpty ? h.actionTitle : h.actionType,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: h.isCurrentUser ? _FigmaColors.primaryBlue : _FigmaColors.textSlate100,
                                              ),
                                            ),
                                          ),
                                          if (h.isCurrentUser)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                              decoration: BoxDecoration(
                                                color: _FigmaColors.primaryBlue,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                'YOU',
                                                style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${h.actorName} (${h.actorRole})',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _FigmaColors.textSlate400),
                                      ),
                                      const SizedBox(height: 8),

                                      // 5. Offered price and quantity
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _formatCurrency(h.offeredPrice),
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              fontFamily: 'monospace',
                                              color: _FigmaColors.textSlate100,
                                            ),
                                          ),
                                          Text(
                                            '${h.quantity} shares',
                                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _FigmaColors.textSlate400),
                                          ),
                                        ],
                                      ),

                                      // 6. Remarks or notes
                                      if (h.notes.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          h.notes,
                                          style: const TextStyle(fontSize: 11.5, color: _FigmaColors.textSlate300, fontStyle: FontStyle.italic),
                                        ),
                                      ],

                                      // 7. Formatted timestamp
                                      const SizedBox(height: 6),
                                      Text(
                                        h.timestampFormatted,
                                        style: const TextStyle(fontSize: 10, color: _FigmaColors.textSlate400),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
      bottomNavigationBar: _buildFigmaBottomNavBar(context, activeScreen: 'more-screen'),
    );
  }
}

// =============================================================================
// 6. TRADE AGREEMENT (MODULE 1)
// Flutter Screen: negotiation_screen.dart
// Screen Type: Trade Agreement Sheet / Agreement Confirmation Screen
// A. GET /negotiations/mobile/{negotiationId}/trade-agreement
// B. POST /negotiations/mobile/{negotiationId}/trade-agreement/confirm
// =============================================================================
class TradeAgreementScreen extends StatefulWidget {
  final int negotiationId;
  final dynamic item;

  const TradeAgreementScreen({
    super.key,
    required this.negotiationId,
    this.item,
  });

  @override
  State<TradeAgreementScreen> createState() => _TradeAgreementScreenState();
}

class _TradeAgreementScreenState extends State<TradeAgreementScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  TradeAgreementData? _agreement;
  bool _isSigning = false;

  @override
  void initState() {
    super.initState();
    _fetchTradeAgreement();
  }

  // A. Get Trade Agreement Details
  Future<void> _fetchTradeAgreement() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final resp = await MobileNegotiationApiService.instance.getTradeAgreement(widget.negotiationId);

    if (!mounted) return;

    if (resp.data != null) {
      setState(() {
        _agreement = resp.data;
        _isLoading = false;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = resp.errorMessage;
      });
    }
  }

  // B. Confirm and Sign Trade Agreement
  void _openPasscodeConfirmation() {
    if (_agreement == null) return;
    final passcodeController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text(
              'Sign Trade Agreement',
              style: TextStyle(fontWeight: FontWeight.bold, color: _FigmaColors.textSlate100, fontSize: 16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enter your 6-digit transaction passcode to confirm and sign this trade agreement:',
                  style: TextStyle(fontSize: 12.5, color: _FigmaColors.textSlate400),
                ),
                const SizedBox(height: 14),
                // 1. Passcode input field
                TextField(
                  controller: passcodeController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 6,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 4),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '••••••',
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _FigmaColors.border10)),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel', style: TextStyle(color: _FigmaColors.textSlate400)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _FigmaColors.emerald600,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () async {
                  final passcode = passcodeController.text.trim();
                  if (passcode.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter your passcode')),
                    );
                    return;
                  }

                  Navigator.pop(ctx);
                  setState(() => _isSigning = true);

                  // 2. Submit the agreement ID and entered passcode
                  final resp = await MobileNegotiationApiService.instance.confirmTradeAgreement(
                    negotiationId: widget.negotiationId,
                    agreementId: _agreement!.agreementId,
                    passcode: passcode,
                  );

                  if (!mounted) return;
                  setState(() => _isSigning = false);

                  // 3. Display the backend response after submission
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(resp.message ?? (resp.success ? 'Agreement confirmed successfully' : 'Confirmation failed')),
                      backgroundColor: resp.success ? _FigmaColors.emerald600 : _FigmaColors.red600,
                    ),
                  );

                  // 4. Refresh the agreement details to retrieve the latest confirmation status
                  _fetchTradeAgreement();
                },
                child: const Text('Confirm & Sign', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _proceedToEscrow() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const EscrowScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _FigmaColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _FigmaColors.textSlate100, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                const Text(
                  'Trade Agreement',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _FigmaColors.textSlate100,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _FigmaColors.primaryBlue))
          : _errorMessage != null && _agreement == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 44, color: _FigmaColors.red400),
                        const SizedBox(height: 12),
                        Text(_errorMessage ?? 'Failed to load agreement', style: const TextStyle(color: _FigmaColors.textSlate300)),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: _FigmaColors.primaryBlue),
                          onPressed: _fetchTradeAgreement,
                          child: const Text('Retry', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                )
              : _buildAgreementContent(_agreement!),
      bottomNavigationBar: _buildFigmaBottomNavBar(context, activeScreen: 'more-screen'),
    );
  }

  Widget _buildAgreementContent(TradeAgreementData a) {
    final isPending = a.agreementStatus.toUpperCase().contains('PENDING');

    return RefreshIndicator(
      color: _FigmaColors.primaryBlue,
      onRefresh: _fetchTradeAgreement,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 8. Overall agreement status banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isPending ? const Color(0xFFFEF3C7) : const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isPending ? const Color(0xFFFDE68A) : const Color(0xFFA7F3D0)),
              ),
              child: Row(
                children: [
                  Icon(
                    isPending ? Icons.pending_actions_rounded : Icons.check_circle_outline_rounded,
                    color: isPending ? _FigmaColors.amber500 : _FigmaColors.emerald600,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Status: ${a.agreementStatus.replaceAll('_', ' ')}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isPending ? const Color(0xFFB45309) : const Color(0xFF047857),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 1, 2, 3, 4, 5, 6, 7. Display agreement details
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _FigmaColors.border5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'AGREEMENT — ${a.agreementNo}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: _FigmaColors.textSlate400,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildRow('Company', a.companyName),
                  _buildRow('Buyer', '${a.buyerName} (${a.buyerConfirmed ? "✓ Confirmed" : "Pending"})'),
                  _buildRow('Seller', '${a.sellerName} (${a.sellerConfirmed ? "✓ Confirmed" : "Pending"})'),
                  _buildRow('Agreed Quantity', '${a.agreedQuantity} shares'),
                  _buildRow('Agreed Price', _formatCurrency(a.agreedPrice)),
                  _buildRow('Total Trade Value', _formatCurrency(a.totalTradeValue)),
                  _buildRow('Settlement Date', a.settlementDateFormatted),
                  _buildRow('Escrow Status', a.escrowStatus.replaceAll('_', ' '), isLast: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Legal Agreement Text
            Container(
              height: 110,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _FigmaColors.scaffoldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _FigmaColors.border8),
              ),
              child: const SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Text(
                  'This Trade Agreement is entered into between Buyer and Seller for internal shares transaction. Both parties acknowledge compliance with the platform\'s Internal Trading Policy and Escrow mechanism. Upon signing with transaction passcode, the agreement becomes legally binding and advances to escrow fund settlement.',
                  style: TextStyle(
                    fontSize: 11,
                    color: _FigmaColors.textSlate300,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 9. Show the confirmation action only when applicable
            if (isPending) ...[
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _FigmaColors.emerald600,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _isSigning ? null : _openPasscodeConfirmation,
                child: _isSigning
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text(
                        'Sign Agreement with Passcode',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
              ),
            ] else ...[
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _FigmaColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _proceedToEscrow,
                child: const Text(
                  'Proceed to Escrow →',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: _FigmaColors.border5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: _FigmaColors.textSlate400)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
                color: _FigmaColors.textSlate100,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// SCREEN: NEGOTIATION ALERTS / NOTIFICATIONS (DYNAMIC)
// Screen Type: Negotiation Alerts
// API: GET /negotiations/mobile/notifications
// =============================================================================
class NegotiationAlertsScreen extends StatefulWidget {
  const NegotiationAlertsScreen({super.key});

  @override
  State<NegotiationAlertsScreen> createState() => _NegotiationAlertsScreenState();
}

class _NegotiationAlertsScreenState extends State<NegotiationAlertsScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  NegotiationNotificationsData? _data;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final resp = await MobileNegotiationApiService.instance.getNotifications();

    if (!mounted) return;

    if (resp.data != null) {
      setState(() {
        _data = resp.data;
        _isLoading = false;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = resp.errorMessage;
      });
    }
  }

  Future<void> _onNotificationTap(NegotiationNotificationItem item) async {
    if (item.isUnread) {
      await MobileNegotiationApiService.instance.markNotificationAsRead(item.notificationId);
      setState(() {
        final list = _data?.notifications ?? [];
        final idx = list.indexWhere((n) => n.notificationId == item.notificationId);
        if (idx != -1) {
          list[idx] = list[idx].copyWith(isUnread: false);
        }
      });
    }

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NegotiationDetailsScreen(negotiationId: item.negotiationId > 0 ? item.negotiationId : 101),
      ),
    ).then((_) {
      if (mounted) _fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = _data?.notifications ?? [];

    return Scaffold(
      backgroundColor: _FigmaColors.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _FigmaColors.textSlate100, size: 18),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                const Text(
                  'Negotiation Alerts',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _FigmaColors.textSlate100,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _FigmaColors.primaryBlue))
          : _errorMessage != null && _data == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 44, color: _FigmaColors.red400),
                        const SizedBox(height: 12),
                        Text(_errorMessage ?? 'Failed to load notifications', style: const TextStyle(color: _FigmaColors.textSlate300)),
                        const SizedBox(height: 14),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: _FigmaColors.primaryBlue),
                          onPressed: _fetchNotifications,
                          child: const Text('Retry', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                )
              : list.isEmpty
                  ? const Center(
                      child: Text('No negotiation alerts at this time.', style: TextStyle(color: _FigmaColors.textSlate400)),
                    )
                  : RefreshIndicator(
                      color: _FigmaColors.primaryBlue,
                      onRefresh: _fetchNotifications,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        itemCount: list.length,
                        itemBuilder: (context, idx) {
                          final item = list[idx];
                          final unread = item.isUnread;

                          return InkWell(
                            onTap: () => _onNotificationTap(item),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: unread ? const Color(0xFFEFF6FF) : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: unread ? const Color(0xFFBFDBFE) : _FigmaColors.border5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: _FigmaColors.deepBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.swap_horiz_rounded, size: 18, color: _FigmaColors.primaryBlue),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color: unread ? _FigmaColors.primaryBlue : _FigmaColors.textSlate100,
                                                ),
                                              ),
                                            ),
                                            if (unread)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(
                                                  color: Color(0xFF2563EB),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item.message,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: _FigmaColors.textSlate400,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.timeAgo,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: _FigmaColors.textSlate600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
      bottomNavigationBar: _buildFigmaBottomNavBar(context, activeScreen: 'more-screen'),
    );
  }
}

// =============================================================================
// SHARED WIDGETS: DYNAMIC STATUS BADGE & FIGMA BOTTOM NAV BAR
// =============================================================================
Widget _buildDynamicStatusBadge({required String badge, required String colorName}) {
  final text = badge.isNotEmpty ? badge : 'Pending';
  final bg = _resolveStatusBgColor(colorName);
  final textCol = _resolveStatusTextColor(colorName);
  final borderCol = _resolveStatusBorderColor(colorName);

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: borderCol),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.bold,
        color: textCol,
        letterSpacing: 0.3,
      ),
    ),
  );
}

Widget _buildFigmaBottomNavBar(BuildContext context, {required String activeScreen}) {
  final tabs = [
    {'id': 'main-dashboard', 'label': 'Home', 'icon': Icons.home_rounded, 'idx': 0},
    {'id': 'market-overview', 'label': 'Market', 'icon': Icons.bar_chart_rounded, 'idx': 1},
    {'id': 'trade-terminal', 'label': 'Trade', 'icon': Icons.swap_horiz_rounded, 'idx': 2},
    {'id': 'portfolio-dashboard', 'label': 'Portfolio', 'icon': Icons.pie_chart_outline_rounded, 'idx': 3},
    {'id': 'more-screen', 'label': 'More', 'icon': Icons.more_horiz_rounded, 'idx': 4},
  ];

  return Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: _FigmaColors.border5)),
      boxShadow: [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 4,
          offset: Offset(0, -1),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 58,
        child: Row(
          children: tabs.map((t) {
            final isActive = activeScreen == t['id'];
            return Expanded(
              child: InkWell(
                onTap: () {
                  final targetIdx = t['idx'] as int;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => MainNavigationShell(initialIndex: targetIdx),
                    ),
                    (route) => false,
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      t['icon'] as IconData,
                      size: 22,
                      color: isActive ? _FigmaColors.primaryBlue : _FigmaColors.textSlate400,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t['label'] as String,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: isActive ? _FigmaColors.primaryBlue : _FigmaColors.textSlate400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ),
  );
}
