import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/mobile_portfolio_models.dart';
import '../services/mobile_portfolio_api_service.dart';

/// Dedicated Return Analysis screen driven by live backend portfolio metrics.
class ReturnAnalysisScreen extends StatefulWidget {
  const ReturnAnalysisScreen({super.key});

  @override
  State<ReturnAnalysisScreen> createState() => _ReturnAnalysisScreenState();
}

class _ReturnAnalysisScreenState extends State<ReturnAnalysisScreen> {
  MobilePortfolioData? _portfolioData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final resp = await MobilePortfolioApiService.instance.getMobilePortfolio();
      if (!mounted) return;
      setState(() {
        if (resp.success && resp.data != null) {
          _portfolioData = resp.data;
        }
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<({String label, double heightFactor, Color color})> _computeBars(MobilePortfolioData? data) {
    if (data == null) return const [];
    final totalPct = data.totalGainLossPct.abs();
    final pricePct = data.investedCapital > 0
        ? (data.unrealizedPL.abs() / data.investedCapital) * 100.0
        : 0.0;
    final realizedPct = data.investedCapital > 0
        ? (data.realizedPL.abs() / data.investedCapital) * 100.0
        : 0.0;
    final maxPct = [totalPct, pricePct, realizedPct].reduce(math.max);
    if (maxPct <= 0) return const [];

    return [
      (label: 'Total', heightFactor: (totalPct / maxPct).clamp(0.0, 1.0), color: const Color(0xFF00A86B)),
      (label: 'Unrealized', heightFactor: (pricePct / maxPct).clamp(0.0, 1.0), color: const Color(0xFF8B5CF6)),
      (label: 'Realized', heightFactor: (realizedPct / maxPct).clamp(0.0, 1.0), color: const Color(0xFF257BF4)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    const double maxBarHeight = 160.0;
    final bars = _computeBars(_portfolioData);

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
          'Return Analysis',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.navyText,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _buildIconBar(7),
                            const SizedBox(width: 2.5),
                            _buildIconBar(13),
                            const SizedBox(width: 2.5),
                            _buildIconBar(10),
                          ],
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Return Analysis',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navyText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 36),
                    if (bars.isEmpty)
                      const SizedBox(
                        height: maxBarHeight,
                        child: Center(
                          child: Text(
                            'No return analysis data available',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    else ...[
                      SizedBox(
                        height: maxBarHeight,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: bars.map((bar) {
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: bar.heightFactor > 0
                                      ? Container(
                                          height: maxBarHeight * bar.heightFactor,
                                          decoration: BoxDecoration(
                                            color: bar.color,
                                            borderRadius: const BorderRadius.vertical(
                                              top: Radius.circular(4),
                                            ),
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      Container(
                        height: 1,
                        color: const Color(0xFFE2E8F0),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: bars.map((bar) {
                          return Expanded(
                            child: Text(
                              bar.label,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildIconBar(double height) {
    return Container(
      width: 2,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.navyText,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}
