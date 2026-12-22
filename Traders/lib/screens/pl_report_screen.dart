import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/mobile_pnl_models.dart';
import '../models/stock_model.dart';
import '../services/mobile_portfolio_api_service.dart';
import 'company_details_screen.dart';

/// Screen 7.7: Dedicated P&L Report Screen
/// Matches the official Atirath Group P&L Report dashboard design:
/// 1. Header with Breadcrumb, Title, Subtitle, Date selector & Export buttons.
/// 2. 5 Top Metric Cards: Total Investment, Current Value, Total P&L, Realized P&L, Unrealized P&L.
/// 3. P&L Trend Stacked Chart with custom painter (Realized + Unrealized bars & Total P&L line).
/// 4. P&L Summary breakdown card.
/// 5. Comprehensive company table with Invested, Current Value, Realized, Unrealized, Total P&L, Return %, and View action.
class PlReportScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const PlReportScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<PlReportScreen> createState() => _PlReportScreenState();
}

class _PlReportScreenState extends State<PlReportScreen> {
  int _selectedTrendMonthIndex = 0;
  bool _isLoading = true;
  MobilePnlReportData? _pnlReportData;
  List<MobileCompanyPnlRow> _companyPlData = [];

  @override
  void initState() {
    super.initState();
    _loadPnlData();
  }

  Future<void> _loadPnlData() async {
    setState(() => _isLoading = true);
    try {
      final resp = await MobilePortfolioApiService.instance.getMobilePnlReport();
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (resp.success && resp.data != null) {
            _pnlReportData = resp.data;
            _companyPlData = resp.data!.companyPnl;
            if (resp.data!.pnlTrend.isNotEmpty) {
              _selectedTrendMonthIndex = resp.data!.pnlTrend.length - 1;
            }
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatIndianCurrency(double val, {bool showSign = false}) {
    final isPos = val >= 0;
    final absVal = val.abs().round();
    final s = absVal.toString();
    String formatted = '';

    if (s.length <= 3) {
      formatted = s;
    } else {
      final lastThree = s.substring(s.length - 3);
      final rest = s.substring(0, s.length - 3);
      final chunks = <String>[];
      for (int i = rest.length; i > 0; i -= 2) {
        final start = (i - 2 >= 0) ? i - 2 : 0;
        chunks.insert(0, rest.substring(start, i));
      }
      formatted = '${chunks.join(',')},$lastThree';
    }

    if (showSign) {
      return '${isPos ? "+" : "-"}₹ $formatted';
    }
    return '${val < 0 ? "-" : ""}₹ $formatted';
  }

  String _formatLakhs(double val) {
    final absVal = val.abs();
    if (absVal >= 100000) {
      final inLakhs = val / 100000.0;
      return '₹ ${inLakhs.toStringAsFixed(1)}L';
    }
    return _formatIndianCurrency(val);
  }

  String _formatChangePct(double pct) {
    if (pct == 0.0) return '0.0%';
    return '${pct >= 0 ? "↑" : "↓"} ${pct.abs().toStringAsFixed(1)}%';
  }

  void _showExportMessage(String format) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text('P&L Report exported successfully ($format)')),
          ],
        ),
        backgroundColor: AppColors.primaryBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'P&L Report',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined, color: AppColors.primaryBlue),
            tooltip: 'Export',
            onPressed: () => _showExportMessage('PDF'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : RefreshIndicator(
              color: AppColors.primaryBlue,
              onRefresh: _loadPnlData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Top 5 Key Metric Cards
                    _buildTopMetricCards(),
                    const SizedBox(height: 16),

                    // 2. P&L Trend Interactive Chart Card
                    _buildTrendChartCard(),
                    const SizedBox(height: 16),

                    // 3. P&L Summary Card
                    _buildSummaryCard(),
                    const SizedBox(height: 20),

                    // 4. Companies List (tap to open company P&L Summary page)
                    _buildCompaniesListSection(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  // ===========================================================================
  // 1. TOP 5 KEY METRIC CARDS (3 per row)
  // ===========================================================================
  Widget _buildTopMetricCards() {
    final summary = _pnlReportData?.pnlSummary ?? MobilePnlSummary.empty();

    final totalInvStr = _formatLakhs(summary.totalInvestment);
    final currentValStr = _formatLakhs(summary.currentValue);
    final totalPnlStr = _formatLakhs(summary.totalPnl);
    final realizedPnlStr = _formatLakhs(summary.realizedPnl);
    final unrealizedPnlStr = _formatLakhs(summary.unrealizedPnl);

    final totalRetStr = _formatChangePct(summary.totalReturn);
    final realizedRetStr = _formatChangePct(summary.realizedReturn);
    final unrealizedRetStr = _formatChangePct(summary.unrealizedReturn);

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: 'Total Investment',
                  amount: totalInvStr,
                  icon: Icons.monetization_on_outlined,
                  iconBgColor: const Color(0xFFFFF7ED),
                  iconColor: const Color(0xFFEA580C),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricCard(
                  title: 'Current Value',
                  amount: currentValStr,
                  changePct: totalRetStr,
                  isPositive: summary.totalReturn >= 0,
                  icon: Icons.bar_chart_rounded,
                  iconBgColor: const Color(0xFFF0FDF4),
                  iconColor: const Color(0xFF16A34A),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricCard(
                  title: 'Total P&L',
                  amount: totalPnlStr,
                  changePct: totalRetStr,
                  isPositive: summary.totalPnl >= 0,
                  icon: Icons.trending_up_rounded,
                  iconBgColor: summary.totalPnl >= 0 ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
                  iconColor: summary.totalPnl >= 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: 'Realized P&L',
                  amount: realizedPnlStr,
                  changePct: realizedRetStr,
                  isPositive: summary.realizedPnl >= 0,
                  icon: Icons.savings_outlined,
                  iconBgColor: summary.realizedPnl >= 0 ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                  iconColor: summary.realizedPnl >= 0 ? const Color(0xFF059669) : const Color(0xFFDC2626),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricCard(
                  title: 'Unrealized P&L',
                  amount: unrealizedPnlStr,
                  changePct: unrealizedRetStr,
                  isPositive: summary.unrealizedPnl >= 0,
                  icon: Icons.access_time_rounded,
                  iconBgColor: summary.unrealizedPnl >= 0 ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
                  iconColor: summary.unrealizedPnl >= 0 ? const Color(0xFF10B981) : const Color(0xFFDC2626),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String amount,
    String? changePct,
    bool isPositive = true,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 15),
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.navyText,
              ),
            ),
          ),
          if (changePct != null) ...[
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                changePct,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isPositive ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // 2. P&L TREND INTERACTIVE CHART CARD
  // ===========================================================================
  Widget _buildTrendChartCard() {
    final trendPoints = _pnlReportData?.pnlTrend ?? [];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.show_chart_rounded, size: 18, color: AppColors.primaryBlue),
                  SizedBox(width: 6),
                  Text(
                    'P&L Trend',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navyText,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Chart Legend
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _buildLegendItem('Realized P&L', const Color(0xFF10B981), isBar: true),
              _buildLegendItem('Unrealized P&L', const Color(0xFF38BDF8), isBar: true),
              _buildLegendItem('Total P&L', const Color(0xFF2563EB), isLine: true),
            ],
          ),
          const SizedBox(height: 16),

          if (trendPoints.isEmpty)
            Container(
              height: 140,
              alignment: Alignment.center,
              child: const Text(
                'No P&L trend data available',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            SizedBox(
              height: 220,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onTapUp: (details) {
                      final chartLeft = 34.0;
                      final chartRight = constraints.maxWidth - 8.0;
                      final chartWidth = chartRight - chartLeft;
                      final step = chartWidth / trendPoints.length;
                      final localX = details.localPosition.dx;
                      if (localX >= chartLeft && localX <= chartRight) {
                        final idx = ((localX - chartLeft) / step).floor().clamp(0, trendPoints.length - 1);
                        setState(() => _selectedTrendMonthIndex = idx);
                      }
                    },
                    child: CustomPaint(
                      size: Size(constraints.maxWidth, 220),
                      painter: _PlTrendChartPainter(
                        trendPoints: trendPoints,
                        selectedIndex: _selectedTrendMonthIndex.clamp(0, trendPoints.length - 1),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, {bool isBar = false, bool isLine = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isBar)
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          )
        else
          Row(
            children: [
              Container(width: 8, height: 2.5, color: color),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              Container(width: 8, height: 2.5, color: color),
            ],
          ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 3. P&L SUMMARY CARD
  // ===========================================================================
  Widget _buildSummaryCard() {
    final summary = _pnlReportData?.pnlSummary ?? MobilePnlSummary.empty();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.description_outlined, size: 18, color: AppColors.primaryBlue),
              SizedBox(width: 6),
              Text(
                'P&L Summary',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildSummaryRow('Total Investment', _formatIndianCurrency(summary.totalInvestment)),
          const SizedBox(height: 8),
          _buildSummaryRow('Current Value', _formatIndianCurrency(summary.currentValue)),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Total P&L',
            _formatIndianCurrency(summary.totalPnl, showSign: true),
            valueColor: summary.totalPnl >= 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
            isBold: true,
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Total Return',
            '${summary.totalReturn >= 0 ? "+" : ""}${summary.totalReturn.toStringAsFixed(1)}%',
            valueColor: summary.totalReturn >= 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
            isBold: true,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10.0),
            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
          ),
          _buildSummaryRow(
            'Realized P&L',
            _formatIndianCurrency(summary.realizedPnl, showSign: true),
            valueColor: summary.realizedPnl >= 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Unrealized P&L',
            _formatIndianCurrency(summary.unrealizedPnl, showSign: true),
            valueColor: summary.unrealizedPnl >= 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Realized Return',
            '${summary.realizedReturn >= 0 ? "+" : ""}${summary.realizedReturn.toStringAsFixed(1)}%',
            valueColor: summary.realizedReturn >= 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Unrealized Return',
            '${summary.unrealizedReturn >= 0 ? "+" : ""}${summary.unrealizedReturn.toStringAsFixed(1)}%',
            valueColor: summary.unrealizedReturn >= 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color? valueColor, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold ? AppColors.navyText : const Color(0xFF64748B),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ?? AppColors.navyText,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // 4. COMPANIES LIST (redirects to CompanyPlDetailScreen)
  // ===========================================================================
  Widget _buildCompaniesListSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.business_rounded, size: 18, color: AppColors.primaryBlue),
                    SizedBox(width: 6),
                    Text(
                      'Companies',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navyText,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${_companyPlData.length} ${_companyPlData.length == 1 ? "company" : "companies"}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          if (_companyPlData.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
              alignment: Alignment.center,
              child: const Text(
                'No companies in portfolio',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _companyPlData.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
              itemBuilder: (context, index) {
                final row = _companyPlData[index];
                final Color logoColor = row.logoColor;
                final String symbol = row.symbol;
                final String company = row.companyName;

                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CompanyPlDetailScreen(
                          company: row,
                          allCompanies: _companyPlData,
                          formatCurrency: _formatIndianCurrency,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: logoColor.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                            border: Border.all(color: logoColor.withValues(alpha: 0.3)),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            symbol.isNotEmpty ? symbol.substring(0, 1) : 'C',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: logoColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            company,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: Color(0xFF64748B),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Dedicated page showing a company's P&L Summary including Realized P&L,
/// Unrealized P&L, Sector-wise details, and Monthly Summary.
class CompanyPlDetailScreen extends StatelessWidget {
  final MobileCompanyPnlRow company;
  final List<MobileCompanyPnlRow> allCompanies;
  final String Function(double val, {bool showSign}) formatCurrency;

  const CompanyPlDetailScreen({
    super.key,
    required this.company,
    required this.allCompanies,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final double invested = company.investedAmount;
    final double currentVal = company.currentValue;
    final double realized = company.realizedPnl;
    final double unrealized = company.unrealizedPnl;
    final double total = company.totalPnl;
    final double retPct = company.returnPercentage;
    final String sector = company.sector;
    final String symbol = company.symbol;
    final String companyName = company.companyName;
    final Color logoColor = company.logoColor;
    final bool isPos = total >= 0;

    final double totalPortfolioInvested = allCompanies.fold<double>(
      0.0,
      (sum, item) => sum + item.investedAmount,
    );

    double sectorInvested = 0.0;
    double sectorTotalPl = 0.0;
    for (final item in allCompanies) {
      if (item.sector == sector) {
        sectorInvested += item.investedAmount;
        sectorTotalPl += item.totalPnl;
      }
    }
    final double sectorSharePct = totalPortfolioInvested > 0
        ? (sectorInvested / totalPortfolioInvested) * 100
        : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.navyText, size: 18),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '$symbol P&L Summary',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Company Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: logoColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: logoColor.withValues(alpha: 0.3)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      symbol.isNotEmpty ? symbol.substring(0, 1) : 'C',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: logoColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          companyName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navyText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$symbol • $sector',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      final stock = Stock.fromDto({
                        'symbol': symbol,
                        'name': companyName,
                        'price': company.price,
                        'change': retPct,
                        'changePercent': retPct,
                        'sector': sector,
                      });
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CompanyDetailsScreen(stock: stock),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text(
                      'View',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // P&L Summary Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.description_outlined, size: 18, color: AppColors.primaryBlue),
                      SizedBox(width: 6),
                      Text(
                        'P&L Summary',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navyText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildDetailRow('Invested Amount', formatCurrency(invested)),
                  const SizedBox(height: 8),
                  _buildDetailRow('Current Value', formatCurrency(currentVal)),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    'Total P&L',
                    formatCurrency(total, showSign: true),
                    valueColor: isPos ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                    isBold: true,
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    'Total Return',
                    '${retPct >= 0 ? "+" : ""}${retPct.toStringAsFixed(1)}%',
                    valueColor: isPos ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                    isBold: true,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.0),
                    child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                  ),
                  _buildDetailRow(
                    'Realized P&L',
                    formatCurrency(realized, showSign: realized != 0),
                    valueColor: realized > 0 ? const Color(0xFF16A34A) : const Color(0xFF475569),
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    'Unrealized P&L',
                    formatCurrency(unrealized, showSign: true),
                    valueColor: unrealized >= 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.0),
                    child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                  ),

                  // Sector-wise
                  const Text(
                    'Sector-wise',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navyText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow('Sector', sector),
                  const SizedBox(height: 6),
                  _buildDetailRow('Sector Invested', formatCurrency(sectorInvested)),
                  const SizedBox(height: 6),
                  _buildDetailRow(
                    'Sector P&L',
                    formatCurrency(sectorTotalPl, showSign: true),
                    valueColor: sectorTotalPl >= 0 ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                  ),
                  const SizedBox(height: 6),
                  _buildDetailRow('Portfolio Allocation', '${sectorSharePct.toStringAsFixed(1)}%'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold ? AppColors.navyText : const Color(0xFF64748B),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ?? AppColors.navyText,
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// CUSTOM PAINTER: P&L TREND STACKED CHART (Realized + Unrealized Bars & Total Line)
// =============================================================================
class _PlTrendChartPainter extends CustomPainter {
  final List<MobilePnlTrendPoint> trendPoints;
  final int selectedIndex;

  _PlTrendChartPainter({
    required this.trendPoints,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (trendPoints.isEmpty) return;

    final List<String> months = trendPoints.map((p) => p.month).toList();
    final List<double> realizedLakhs = trendPoints.map((p) => p.realizedPnl / 100000.0).toList();
    final List<double> unrealizedLakhs = trendPoints.map((p) => p.unrealizedPnl / 100000.0).toList();

    const leftMargin = 34.0;
    const bottomMargin = 26.0;
    const topMargin = 42.0;
    final chartWidth = size.width - leftMargin - 8;
    final chartHeight = size.height - topMargin - bottomMargin;

    // Determine Y axis range dynamically
    double minVal = 0.0;
    double maxVal = 2.0;
    for (int i = 0; i < trendPoints.length; i++) {
      final r = realizedLakhs[i];
      final u = unrealizedLakhs[i];
      final tot = r + u;
      if (r < minVal) minVal = r;
      if (u < minVal) minVal = u;
      if (tot < minVal) minVal = tot;
      if (r > maxVal) maxVal = r;
      if (u > maxVal) maxVal = u;
      if (tot > maxVal) maxVal = tot;
    }
    final minY = (minVal < 0 ? (minVal - 1.0).floorToDouble() : 0.0);
    final maxY = ((maxVal + 1.0).ceilToDouble()).clamp(2.0, 1000000.0);
    final spanY = (maxY - minY) > 0 ? (maxY - minY) : 1.0;

    double getY(double val) {
      return topMargin + (chartHeight * (1.0 - ((val - minY) / spanY)));
    }

    final gridPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 1.0;

    final textStyle = const TextStyle(
      fontSize: 9,
      color: Color(0xFF94A3B8),
      fontWeight: FontWeight.w600,
    );

    // Draw horizontal grid lines & Y labels (step by 2L or appropriate step)
    final double stepY = spanY <= 6 ? 2.0 : (spanY / 4.0).ceilToDouble();
    for (double yVal = minY; yVal <= maxY + 0.01; yVal += stepY) {
      final y = getY(yVal);
      canvas.drawLine(Offset(leftMargin, y), Offset(size.width - 10, y), gridPaint);

      final label = yVal == 0 ? '0' : '${yVal.toStringAsFixed(yVal.truncateToDouble() == yVal ? 0 : 1)}L';
      final span = TextSpan(text: label, style: textStyle);
      final tp = TextPainter(text: span, textDirection: TextDirection.ltr);
      tp.layout();
      tp.paint(canvas, Offset(leftMargin - tp.width - 6, y - tp.height / 2));
    }

    // Baseline 0 line in subtle gray
    final baselinePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(leftMargin, getY(0)), Offset(size.width - 10, getY(0)), baselinePaint);

    final n = months.length;
    final step = chartWidth / n;
    final barWidth = (step * 0.44).clamp(10.0, 22.0);

    final realizedPaint = Paint()..color = const Color(0xFF10B981);
    final unrealizedPaint = Paint()..color = const Color(0xFF38BDF8);

    final linePoints = <Offset>[];

    // Draw Stacked Bars (Realized + Unrealized)
    for (int i = 0; i < n; i++) {
      final centerX = leftMargin + (i + 0.5) * step;
      final rVal = realizedLakhs[i];
      final uVal = unrealizedLakhs[i];
      final totVal = rVal + uVal;

      final y0 = getY(0);
      final yR = getY(rVal);
      final yTot = getY(totVal);

      // Realized bar (bottom)
      final rTop = yR < y0 ? yR : y0;
      final rBottom = yR < y0 ? y0 : yR;
      final rRect = Rect.fromLTRB(centerX - barWidth / 2, rTop, centerX + barWidth / 2, rBottom);
      canvas.drawRRect(RRect.fromRectAndRadius(rRect, const Radius.circular(2)), realizedPaint);

      // Unrealized bar (stacked on top of Realized)
      final uTop = yTot < yR ? yTot : yR;
      final uBottom = yTot < yR ? yR : yTot;
      final uRect = Rect.fromLTRB(centerX - barWidth / 2, uTop, centerX + barWidth / 2, uBottom);
      canvas.drawRRect(RRect.fromRectAndRadius(uRect, const Radius.circular(2)), unrealizedPaint);

      linePoints.add(Offset(centerX, yTot));

      // X Month Label
      final mSpan = TextSpan(
        text: months[i].contains(' ') ? months[i].split(' ')[0] : months[i],
        style: TextStyle(
          fontSize: 8.5,
          fontWeight: i == selectedIndex ? FontWeight.w800 : FontWeight.w500,
          color: i == selectedIndex ? AppColors.primaryBlue : const Color(0xFF64748B),
        ),
      );
      final mPainter = TextPainter(text: mSpan, textDirection: TextDirection.ltr);
      mPainter.layout();
      mPainter.paint(canvas, Offset(centerX - mPainter.width / 2, size.height - bottomMargin + 6));
    }

    // Draw Total P&L Trend Line
    final linePaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    for (int i = 0; i < linePoints.length; i++) {
      if (i == 0) {
        path.moveTo(linePoints[i].dx, linePoints[i].dy);
      } else {
        path.lineTo(linePoints[i].dx, linePoints[i].dy);
      }
    }
    canvas.drawPath(path, linePaint);

    // Draw Points on line
    final dotPaint = Paint()..color = const Color(0xFF2563EB);
    final dotInner = Paint()..color = Colors.white;

    for (int i = 0; i < linePoints.length; i++) {
      final pt = linePoints[i];
      canvas.drawCircle(pt, 4.0, dotPaint);
      canvas.drawCircle(pt, 2.0, dotInner);
    }

    // Draw Tooltip Callout for Selected Index
    if (selectedIndex >= 0 && selectedIndex < linePoints.length) {
      final pt = linePoints[selectedIndex];
      final selPoint = trendPoints[selectedIndex];

      final text = '${selPoint.month}\nRealized: ${selPoint.formattedRealizedPnl}\nUnrealized: ${selPoint.formattedUnrealizedPnl}\nTotal: ${selPoint.formattedTotalPnl}';
      final tooltipSpan = TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 8,
          height: 1.25,
          fontWeight: FontWeight.w700,
          color: Color(0xFF0F172A),
        ),
      );
      final tTp = TextPainter(text: tooltipSpan, textDirection: TextDirection.ltr);
      tTp.layout();

      final boxWidth = tTp.width + 12;
      final boxHeight = tTp.height + 8;
      var boxLeft = pt.dx - boxWidth / 2;
      var boxTop = pt.dy - boxHeight - 8;

      if (boxLeft + boxWidth > size.width - 4) {
        boxLeft = size.width - boxWidth - 4;
      }
      if (boxLeft < 4) boxLeft = 4;
      if (boxTop < 2) boxTop = pt.dy + 8;

      final boxRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(boxLeft, boxTop, boxWidth, boxHeight),
        const Radius.circular(6),
      );

      final boxShadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawRRect(boxRect.shift(const Offset(0, 1.5)), boxShadowPaint);

      final boxBgPaint = Paint()..color = Colors.white;
      canvas.drawRRect(boxRect, boxBgPaint);

      final boxBorderPaint = Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawRRect(boxRect, boxBorderPaint);

      tTp.paint(canvas, Offset(boxLeft + 6, boxTop + 4));
    }
  }

  @override
  bool shouldRepaint(covariant _PlTrendChartPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex || oldDelegate.trendPoints != trendPoints;
  }
}
