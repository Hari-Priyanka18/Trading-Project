import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/mobile_portfolio_models.dart';
import '../models/stock_model.dart';
import '../services/mobile_portfolio_api_service.dart';
import 'company_details_screen.dart';

/// Screen 7.8: Ownership Statement (Figma Reference: 07 — Portfolio / 7.8 Ownership Statement)
class OwnershipStatementScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const OwnershipStatementScreen({
    super.key,
    this.onSwitchTab,
  });

  @override
  State<OwnershipStatementScreen> createState() => _OwnershipStatementScreenState();
}

class _OwnershipStatementScreenState extends State<OwnershipStatementScreen> {
  bool _isLoading = true;
  MobilePortfolioData? _portfolioData;

  @override
  void initState() {
    super.initState();
    _loadPortfolio();
  }

  Future<void> _loadPortfolio() async {
    setState(() => _isLoading = true);
    try {
      final resp = await MobilePortfolioApiService.instance.getMobilePortfolio();
      if (!mounted) return;
      if (resp.success && resp.data != null) {
        setState(() {
          _portfolioData = resp.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _portfolioData = MobilePortfolioData.empty();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _portfolioData = MobilePortfolioData.empty();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final holdings = _portfolioData?.holdings ?? const [];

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
          'Ownership Statement',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  children: [
                    // Top Statement Info Banner (Figma 7.8)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              size: 20,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Depository Participant: IN-DP-882109',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navyText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Audited Closing: ${_portfolioData?.formattedTotalPortfolioValue ?? "₹ 0"} · ${holdings.length} Holdings',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Downloading Certified Ownership Statement...'),
                                  backgroundColor: AppColors.navyDark,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.download_rounded,
                                size: 16,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Ownership Cards List (Figma 7.8)
                    if (holdings.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderSubtle, width: 1.2),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.pie_chart_outline, size: 48, color: AppColors.slateGray400),
                            SizedBox(height: 12),
                            Text(
                              'No shareholding records found.',
                              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    else
                      ...holdings.map((h) {
                        final stock = Stock.fromDto({
                          'symbol': h.symbol,
                          'name': h.name,
                          'price': h.currentPrice,
                        });
                        final double ownershipPct = (h.shares > 0) ? (h.shares / 100000.0) * 100 : 0.0;
                        final int totalShares = h.shares;
                        final int availableShares = h.available;
                        final int lockedShares = h.locked;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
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
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => CompanyDetailsScreen(stock: stock),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      // Top Row: Company Name & Code (Left) | Ownership % (Right)
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  h.name,
                                                  style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.navyText,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  h.symbol,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: AppColors.textSecondary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: AppColors.metricCardBgBlue,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${ownershipPct.toStringAsFixed(4)}%',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.primaryBlue,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      const Divider(height: 1, color: AppColors.borderSubtle),
                                      const SizedBox(height: 12),

                                      // 3 Columns: Total Shares | Available | Locked
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          _buildShareStatCol('TOTAL SHARES', '$totalShares sh'),
                                          _buildShareStatCol('AVAILABLE', '$availableShares sh', valueColor: AppColors.stockGreen),
                                          _buildShareStatCol('IN ESCROW', '$lockedShares sh', valueColor: lockedShares > 0 ? AppColors.stockAmber : AppColors.textSecondary),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildShareStatCol(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor ?? AppColors.navyText,
          ),
        ),
      ],
    );
  }
}
