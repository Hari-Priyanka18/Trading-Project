import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class MobilePnlTrendPoint {
  final String month;
  final double realizedPnl;
  final double unrealizedPnl;
  final double totalPnl;
  final String formattedRealizedPnl;
  final String formattedUnrealizedPnl;
  final String formattedTotalPnl;

  const MobilePnlTrendPoint({
    required this.month,
    required this.realizedPnl,
    required this.unrealizedPnl,
    required this.totalPnl,
    required this.formattedRealizedPnl,
    required this.formattedUnrealizedPnl,
    required this.formattedTotalPnl,
  });

  factory MobilePnlTrendPoint.fromJson(Map<String, dynamic> json) {
    return MobilePnlTrendPoint(
      month: (json['month'] ?? '').toString(),
      realizedPnl: (json['realizedPnl'] is num) ? (json['realizedPnl'] as num).toDouble() : 0.0,
      unrealizedPnl: (json['unrealizedPnl'] is num) ? (json['unrealizedPnl'] as num).toDouble() : 0.0,
      totalPnl: (json['totalPnl'] is num) ? (json['totalPnl'] as num).toDouble() : 0.0,
      formattedRealizedPnl: (json['formattedRealizedPnl'] ?? '₹ 0').toString(),
      formattedUnrealizedPnl: (json['formattedUnrealizedPnl'] ?? '₹ 0').toString(),
      formattedTotalPnl: (json['formattedTotalPnl'] ?? '₹ 0').toString(),
    );
  }
}

class MobilePnlSummary {
  final double totalInvestment;
  final String formattedTotalInvestment;
  final double currentValue;
  final String formattedCurrentValue;
  final double totalPnl;
  final String formattedTotalPnl;
  final double totalReturn;
  final String formattedTotalReturn;
  final double realizedPnl;
  final String formattedRealizedPnl;
  final double unrealizedPnl;
  final String formattedUnrealizedPnl;
  final double realizedReturn;
  final String formattedRealizedReturn;
  final double unrealizedReturn;
  final String formattedUnrealizedReturn;

  const MobilePnlSummary({
    required this.totalInvestment,
    required this.formattedTotalInvestment,
    required this.currentValue,
    required this.formattedCurrentValue,
    required this.totalPnl,
    required this.formattedTotalPnl,
    required this.totalReturn,
    required this.formattedTotalReturn,
    required this.realizedPnl,
    required this.formattedRealizedPnl,
    required this.unrealizedPnl,
    required this.formattedUnrealizedPnl,
    required this.realizedReturn,
    required this.formattedRealizedReturn,
    required this.unrealizedReturn,
    required this.formattedUnrealizedReturn,
  });

  factory MobilePnlSummary.fromJson(Map<String, dynamic> json) {
    return MobilePnlSummary(
      totalInvestment: (json['totalInvestment'] is num) ? (json['totalInvestment'] as num).toDouble() : 0.0,
      formattedTotalInvestment: (json['formattedTotalInvestment'] ?? '₹ 0').toString(),
      currentValue: (json['currentValue'] is num) ? (json['currentValue'] as num).toDouble() : 0.0,
      formattedCurrentValue: (json['formattedCurrentValue'] ?? '₹ 0').toString(),
      totalPnl: (json['totalPnl'] is num) ? (json['totalPnl'] as num).toDouble() : 0.0,
      formattedTotalPnl: (json['formattedTotalPnl'] ?? '₹ 0').toString(),
      totalReturn: (json['totalReturn'] is num) ? (json['totalReturn'] as num).toDouble() : 0.0,
      formattedTotalReturn: (json['formattedTotalReturn'] ?? '0.0%').toString(),
      realizedPnl: (json['realizedPnl'] is num) ? (json['realizedPnl'] as num).toDouble() : 0.0,
      formattedRealizedPnl: (json['formattedRealizedPnl'] ?? '₹ 0').toString(),
      unrealizedPnl: (json['unrealizedPnl'] is num) ? (json['unrealizedPnl'] as num).toDouble() : 0.0,
      formattedUnrealizedPnl: (json['formattedUnrealizedPnl'] ?? '₹ 0').toString(),
      realizedReturn: (json['realizedReturn'] is num) ? (json['realizedReturn'] as num).toDouble() : 0.0,
      formattedRealizedReturn: (json['formattedRealizedReturn'] ?? '0.0%').toString(),
      unrealizedReturn: (json['unrealizedReturn'] is num) ? (json['unrealizedReturn'] as num).toDouble() : 0.0,
      formattedUnrealizedReturn: (json['formattedUnrealizedReturn'] ?? '0.0%').toString(),
    );
  }

  factory MobilePnlSummary.empty() {
    return const MobilePnlSummary(
      totalInvestment: 0.0,
      formattedTotalInvestment: '₹ 0',
      currentValue: 0.0,
      formattedCurrentValue: '₹ 0',
      totalPnl: 0.0,
      formattedTotalPnl: '₹ 0',
      totalReturn: 0.0,
      formattedTotalReturn: '0.0%',
      realizedPnl: 0.0,
      formattedRealizedPnl: '₹ 0',
      unrealizedPnl: 0.0,
      formattedUnrealizedPnl: '₹ 0',
      realizedReturn: 0.0,
      formattedRealizedReturn: '0.0%',
      unrealizedReturn: 0.0,
      formattedUnrealizedReturn: '0.0%',
    );
  }
}

class MobileCompanyPnlRow {
  final int? companyId;
  final String companyName;
  final String symbol;
  final String companyCode;
  final String sector;
  final int shares;
  final double price;
  final double investedAmount;
  final String formattedInvestedAmount;
  final double currentValue;
  final String formattedCurrentValue;
  final double realizedPnl;
  final String formattedRealizedPnl;
  final double unrealizedPnl;
  final String formattedUnrealizedPnl;
  final double totalPnl;
  final String formattedTotalPnl;
  final double returnPercentage;
  final String formattedReturnPercentage;
  final bool isProfit;
  final Color logoColor;

  const MobileCompanyPnlRow({
    this.companyId,
    required this.companyName,
    required this.symbol,
    required this.companyCode,
    required this.sector,
    required this.shares,
    required this.price,
    required this.investedAmount,
    required this.formattedInvestedAmount,
    required this.currentValue,
    required this.formattedCurrentValue,
    required this.realizedPnl,
    required this.formattedRealizedPnl,
    required this.unrealizedPnl,
    required this.formattedUnrealizedPnl,
    required this.totalPnl,
    required this.formattedTotalPnl,
    required this.returnPercentage,
    required this.formattedReturnPercentage,
    required this.isProfit,
    required this.logoColor,
  });

  factory MobileCompanyPnlRow.fromJson(Map<String, dynamic> json) {
    Color col = AppColors.primaryBlue;
    final hex = (json['colorHex'] ?? '').toString();
    if (hex.startsWith('#') && hex.length == 7) {
      final val = int.tryParse('FF${hex.substring(1)}', radix: 16);
      if (val != null) col = Color(val);
    }

    final sym = (json['symbol'] ?? json['companyCode'] ?? 'ATG').toString();
    final name = (json['companyName'] ?? sym).toString();
    final totPnl = (json['totalPnl'] is num) ? (json['totalPnl'] as num).toDouble() : 0.0;

    return MobileCompanyPnlRow(
      companyId: (json['companyId'] is num) ? (json['companyId'] as num).toInt() : null,
      companyName: name,
      symbol: sym,
      companyCode: (json['companyCode'] ?? sym).toString(),
      sector: (json['sector'] ?? 'Diversified').toString(),
      shares: (json['shares'] is num) ? (json['shares'] as num).toInt() : 0,
      price: (json['currentPrice'] is num) ? (json['currentPrice'] as num).toDouble() : 0.0,
      investedAmount: (json['investedAmount'] is num) ? (json['investedAmount'] as num).toDouble() : 0.0,
      formattedInvestedAmount: (json['formattedInvestedAmount'] ?? '₹ 0').toString(),
      currentValue: (json['currentValue'] is num) ? (json['currentValue'] as num).toDouble() : 0.0,
      formattedCurrentValue: (json['formattedCurrentValue'] ?? '₹ 0').toString(),
      realizedPnl: (json['realizedPnl'] is num) ? (json['realizedPnl'] as num).toDouble() : 0.0,
      formattedRealizedPnl: (json['formattedRealizedPnl'] ?? '₹ 0').toString(),
      unrealizedPnl: (json['unrealizedPnl'] is num) ? (json['unrealizedPnl'] as num).toDouble() : 0.0,
      formattedUnrealizedPnl: (json['formattedUnrealizedPnl'] ?? '₹ 0').toString(),
      totalPnl: totPnl,
      formattedTotalPnl: (json['formattedTotalPnl'] ?? '₹ 0').toString(),
      returnPercentage: (json['returnPercentage'] is num) ? (json['returnPercentage'] as num).toDouble() : 0.0,
      formattedReturnPercentage: (json['formattedReturnPercentage'] ?? '0.0%').toString(),
      isProfit: (json['isProfit'] as bool?) ?? (totPnl >= 0),
      logoColor: col,
    );
  }

  Map<String, dynamic> toLegacyMap() {
    return {
      'company': companyName,
      'symbol': symbol,
      'logoColor': logoColor,
      'sector': sector,
      'invested': investedAmount,
      'currentValue': currentValue,
      'realizedPl': realizedPnl,
      'unrealizedPl': unrealizedPnl,
      'totalPl': totalPnl,
      'returnPct': returnPercentage,
      'shares': shares,
      'price': price,
    };
  }
}

class MobilePnlReportData {
  final String dateRange;
  final List<MobilePnlTrendPoint> pnlTrend;
  final MobilePnlSummary pnlSummary;
  final List<MobileCompanyPnlRow> companyPnl;
  final int totalCompaniesCount;
  final List<String> keyInsights;

  const MobilePnlReportData({
    required this.dateRange,
    required this.pnlTrend,
    required this.pnlSummary,
    required this.companyPnl,
    required this.totalCompaniesCount,
    required this.keyInsights,
  });

  factory MobilePnlReportData.fromJson(Map<String, dynamic> json) {
    final trendList = <MobilePnlTrendPoint>[];
    if (json['pnlTrend'] is List) {
      for (final item in json['pnlTrend']) {
        if (item is Map<String, dynamic>) {
          trendList.add(MobilePnlTrendPoint.fromJson(item));
        }
      }
    }

    final compList = <MobileCompanyPnlRow>[];
    if (json['companyPnl'] is List) {
      for (final item in json['companyPnl']) {
        if (item is Map<String, dynamic>) {
          compList.add(MobileCompanyPnlRow.fromJson(item));
        }
      }
    }

    final insights = <String>[];
    if (json['keyInsights'] is List) {
      for (final e in json['keyInsights']) {
        if (e != null) insights.add(e.toString());
      }
    }

    MobilePnlSummary summary = MobilePnlSummary.empty();
    if (json['pnlSummary'] is Map<String, dynamic>) {
      summary = MobilePnlSummary.fromJson(json['pnlSummary'] as Map<String, dynamic>);
    }

    return MobilePnlReportData(
      dateRange: (json['dateRange'] ?? '').toString(),
      pnlTrend: trendList,
      pnlSummary: summary,
      companyPnl: compList,
      totalCompaniesCount: (json['totalCompaniesCount'] is num)
          ? (json['totalCompaniesCount'] as num).toInt()
          : compList.length,
      keyInsights: insights,
    );
  }

  factory MobilePnlReportData.empty() {
    return MobilePnlReportData(
      dateRange: '',
      pnlTrend: const [],
      pnlSummary: MobilePnlSummary.empty(),
      companyPnl: const [],
      totalCompaniesCount: 0,
      keyInsights: const [],
    );
  }
}
