import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'mobile_action_models.dart';
import 'stock_model.dart';

class MobilePendingActionModel {
  final String id;
  final String title;
  final String subtitle;
  final String urgency;
  final String urgencyColor;
  final String actionText;
  final String targetRoute;

  const MobilePendingActionModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.urgency,
    required this.urgencyColor,
    required this.actionText,
    required this.targetRoute,
  });

  MobilePendingActionModel copyWith({String? title}) {
    return MobilePendingActionModel(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle,
      urgency: urgency,
      urgencyColor: urgencyColor,
      actionText: actionText,
      targetRoute: targetRoute,
    );
  }

  factory MobilePendingActionModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['actionId'] ?? json['pendingActionId'] ?? '';
    final rawTitle = json['title'] ?? json['actionTitle'] ?? json['name'] ?? json['heading'] ?? json['subject'] ?? '';
    final rawSub = json['subtitle'] ?? json['description'] ?? json['desc'] ?? json['body'] ?? json['message'] ?? json['detail'] ?? '';
    final rawUrgency = json['urgency'] ?? json['priority'] ?? json['level'] ?? json['severity'] ?? 'NORMAL';
    final rawColor = json['urgencyColor'] ?? json['color'] ?? json['statusColor'] ?? 'BLUE';
    final rawLabel = json['actionText'] ?? json['actionLabel'] ?? json['buttonText'] ?? json['buttonLabel'] ?? json['cta'] ?? 'View →';
    final rawRoute = json['targetRoute'] ?? json['route'] ?? json['actionRoute'] ?? json['actionUrl'] ?? json['target'] ?? json['action'] ?? json['screen'] ?? 'ESCROW';

    return MobilePendingActionModel(
      id: rawId.toString(),
      title: rawTitle.toString(),
      subtitle: rawSub.toString(),
      urgency: rawUrgency.toString(),
      urgencyColor: rawColor.toString(),
      actionText: rawLabel.toString(),
      targetRoute: rawRoute.toString(),
    );
  }

  factory MobilePendingActionModel.fromActionItem(MobileActionItemModel item) {
    return MobilePendingActionModel(
      id: item.id,
      title: item.title,
      subtitle: item.subtitle,
      urgency: item.urgency,
      urgencyColor: item.urgencyColor,
      actionText: item.actionLabel.isNotEmpty ? item.actionLabel : 'View →',
      targetRoute: item.targetRoute,
    );
  }

  Color get resolvedUrgencyColor {
    switch (urgencyColor.toUpperCase()) {
      case 'RED':
        return AppColors.stockRed;
      case 'AMBER':
      case 'ORANGE':
        return AppColors.stockAmber;
      case 'GREEN':
        return AppColors.stockGreen;
      case 'BLUE':
      default:
        return AppColors.primaryBlue;
    }
  }

  Color get resolvedIconColor {
    switch (targetRoute.toUpperCase()) {
      case 'ESCROW':
        return AppColors.stockAmber;
      case 'NEGOTIATION':
        return AppColors.primaryBlue;
      case 'KYC':
        return AppColors.stockRed;
      default:
        return AppColors.primaryBlue;
    }
  }

  Color get resolvedIconBg {
    switch (targetRoute.toUpperCase()) {
      case 'ESCROW':
        return AppColors.stockAmberBg;
      case 'NEGOTIATION':
        return AppColors.metricCardBgBlue;
      case 'KYC':
        return AppColors.redLightSurface;
      default:
        return AppColors.metricCardBgBlue;
    }
  }

  IconData get resolvedIcon {
    switch (targetRoute.toUpperCase()) {
      case 'ESCROW':
        return Icons.account_balance_outlined;
      case 'NEGOTIATION':
        return Icons.handshake_outlined;
      case 'KYC':
        return Icons.verified_user_outlined;
      default:
        return Icons.notifications_active_outlined;
    }
  }
}

class MobileDashboardHoldingModel {
  final int? companyId;
  final String symbol;
  final String companyName;
  final String shares;
  final int totalShares;
  final String value;
  final double currentValue;
  final String pct;
  final double pnlPercent;
  final bool isPositive;

  const MobileDashboardHoldingModel({
    this.companyId,
    required this.symbol,
    required this.companyName,
    required this.shares,
    required this.totalShares,
    required this.value,
    required this.currentValue,
    required this.pct,
    required this.pnlPercent,
    required this.isPositive,
  });

  factory MobileDashboardHoldingModel.fromJson(Map<String, dynamic> json) {
    final symbol = (json['symbol'] ?? 'STOCK').toString();
    final sharesVal = (json['totalShares'] is num)
        ? (json['totalShares'] as num).toInt()
        : 0;
    final val = (json['currentValue'] is num)
        ? (json['currentValue'] as num).toDouble()
        : 0.0;
    final pnl = (json['pnlPercent'] is num)
        ? (json['pnlPercent'] as num).toDouble()
        : 0.0;

    return MobileDashboardHoldingModel(
      companyId: (json['companyId'] is num) ? (json['companyId'] as num).toInt() : null,
      symbol: symbol,
      companyName: (json['companyName'] ?? symbol).toString(),
      shares: (json['shares'] ?? '$sharesVal shares').toString(),
      totalShares: sharesVal,
      value: (json['value'] ?? '₹ 0').toString(),
      currentValue: val,
      pct: (json['pct'] ?? '+0.00%').toString(),
      pnlPercent: pnl,
      isPositive: json['isPositive'] as bool? ?? (pnl >= 0),
    );
  }

  Stock get toStock {
    final price = totalShares > 0 ? (currentValue / totalShares) : 0.0;
    return Stock.fromDto({
      'symbol': symbol,
      'name': companyName,
      'price': price,
      'change': 0.0,
      'changePercent': pnlPercent,
      'isGainer': isPositive,
    });
  }
}

class MobileDashboardTransactionModel {
  final int id;
  final bool isBuy;
  final String type;
  final String company;
  final String companyName;
  final int shares;
  final double price;
  final String total;
  final String date;
  final String status;

  const MobileDashboardTransactionModel({
    required this.id,
    required this.isBuy,
    required this.type,
    required this.company,
    required this.companyName,
    required this.shares,
    required this.price,
    required this.total,
    required this.date,
    required this.status,
  });

  factory MobileDashboardTransactionModel.fromJson(Map<String, dynamic> json) {
    final isBuy = json['isBuy'] as bool? ?? true;
    final type = (json['type'] ?? (isBuy ? 'Buy' : 'Sell')).toString();
    final company = (json['company'] ?? 'STOCK').toString();
    final shares = (json['shares'] is num) ? (json['shares'] as num).toInt() : 0;
    final price = (json['price'] is num) ? (json['price'] as num).toDouble() : 0.0;
    final total = (json['total'] ?? '₹ 0').toString();
    final date = (json['date'] ?? '-').toString();
    final status = (json['status'] ?? 'Pending').toString();

    return MobileDashboardTransactionModel(
      id: (json['id'] is num) ? (json['id'] as num).toInt() : 0,
      isBuy: isBuy,
      type: type,
      company: company,
      companyName: (json['companyName'] ?? company).toString(),
      shares: shares,
      price: price,
      total: total,
      date: date,
      status: status,
    );
  }
}

class MobileDashboardData {
  final String greeting;
  final String userName;
  final String memberId;
  final String platformSubtitle;

  final double totalPortfolioValue;
  final String formattedTotalValue;
  final double dayChange;
  final String formattedDayChange;
  final double dayChangePercent;
  final String formattedDayChangePercent;
  final bool dayChangePositive;

  final double investedValue;
  final String formattedInvestedValue;

  final double unrealizedPnL;
  final String formattedUnrealizedPnL;
  final bool unrealizedPnLPositive;

  final double realizedPnL;
  final String formattedRealizedPnL;
  final bool realizedPnLPositive;

  final int pendingActionsCount;
  final List<MobilePendingActionModel> pendingActions;
  final List<Stock> marketStocks;
  final List<MobileDashboardHoldingModel> topHoldings;
  final List<MobileDashboardTransactionModel> recentTransactions;

  const MobileDashboardData({
    required this.greeting,
    required this.userName,
    required this.memberId,
    required this.platformSubtitle,
    required this.totalPortfolioValue,
    required this.formattedTotalValue,
    required this.dayChange,
    required this.formattedDayChange,
    required this.dayChangePercent,
    required this.formattedDayChangePercent,
    required this.dayChangePositive,
    required this.investedValue,
    required this.formattedInvestedValue,
    required this.unrealizedPnL,
    required this.formattedUnrealizedPnL,
    required this.unrealizedPnLPositive,
    required this.realizedPnL,
    required this.formattedRealizedPnL,
    required this.realizedPnLPositive,
    required this.pendingActionsCount,
    required this.pendingActions,
    required this.marketStocks,
    required this.topHoldings,
    required this.recentTransactions,
  });

  MobileDashboardData copyWith({
    String? greeting,
    String? userName,
    String? memberId,
    String? platformSubtitle,
    double? totalPortfolioValue,
    String? formattedTotalValue,
    double? dayChange,
    String? formattedDayChange,
    double? dayChangePercent,
    String? formattedDayChangePercent,
    bool? dayChangePositive,
    double? investedValue,
    String? formattedInvestedValue,
    double? unrealizedPnL,
    String? formattedUnrealizedPnL,
    bool? unrealizedPnLPositive,
    double? realizedPnL,
    String? formattedRealizedPnL,
    bool? realizedPnLPositive,
    int? pendingActionsCount,
    List<MobilePendingActionModel>? pendingActions,
    List<Stock>? marketStocks,
    List<MobileDashboardHoldingModel>? topHoldings,
    List<MobileDashboardTransactionModel>? recentTransactions,
  }) {
    return MobileDashboardData(
      greeting: greeting ?? this.greeting,
      userName: userName ?? this.userName,
      memberId: memberId ?? this.memberId,
      platformSubtitle: platformSubtitle ?? this.platformSubtitle,
      totalPortfolioValue: totalPortfolioValue ?? this.totalPortfolioValue,
      formattedTotalValue: formattedTotalValue ?? this.formattedTotalValue,
      dayChange: dayChange ?? this.dayChange,
      formattedDayChange: formattedDayChange ?? this.formattedDayChange,
      dayChangePercent: dayChangePercent ?? this.dayChangePercent,
      formattedDayChangePercent: formattedDayChangePercent ?? this.formattedDayChangePercent,
      dayChangePositive: dayChangePositive ?? this.dayChangePositive,
      investedValue: investedValue ?? this.investedValue,
      formattedInvestedValue: formattedInvestedValue ?? this.formattedInvestedValue,
      unrealizedPnL: unrealizedPnL ?? this.unrealizedPnL,
      formattedUnrealizedPnL: formattedUnrealizedPnL ?? this.formattedUnrealizedPnL,
      unrealizedPnLPositive: unrealizedPnLPositive ?? this.unrealizedPnLPositive,
      realizedPnL: realizedPnL ?? this.realizedPnL,
      formattedRealizedPnL: formattedRealizedPnL ?? this.formattedRealizedPnL,
      realizedPnLPositive: realizedPnLPositive ?? this.realizedPnLPositive,
      pendingActionsCount: pendingActionsCount ?? this.pendingActionsCount,
      pendingActions: pendingActions ?? this.pendingActions,
      marketStocks: marketStocks ?? this.marketStocks,
      topHoldings: topHoldings ?? this.topHoldings,
      recentTransactions: recentTransactions ?? this.recentTransactions,
    );
  }

  factory MobileDashboardData.fromJson(Map<String, dynamic> json) {
    // 1. Pending actions
    final actionsList = (json['pendingActions'] as List<dynamic>?)
            ?.map((e) => MobilePendingActionModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    // 2. Market stocks
    final stocksList = (json['marketStocks'] as List<dynamic>?)
            ?.map((e) => Stock.fromDto(e as Map<String, dynamic>))
            .toList() ??
        const [];

    // 3. Top holdings
    final holdingsList = (json['topHoldings'] as List<dynamic>?)
            ?.map((e) => MobileDashboardHoldingModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    // 4. Recent transactions
    final txnsList = (json['recentTransactions'] as List<dynamic>?)
            ?.map((e) => MobileDashboardTransactionModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return MobileDashboardData(
      greeting: (json['greeting'] ?? 'Good morning,').toString(),
      userName: (json['userName'] ?? '').toString(),
      memberId: (json['memberId'] ?? '').toString(),
      platformSubtitle: (json['platformSubtitle'] ??
              'Atirath Group Internal Share Trading Platform')
          .toString(),
      totalPortfolioValue: (json['totalPortfolioValue'] is num)
          ? (json['totalPortfolioValue'] as num).toDouble()
          : 0.0,
      formattedTotalValue: (json['formattedTotalValue'] ?? '₹ 0').toString(),
      dayChange: (json['dayChange'] is num)
          ? (json['dayChange'] as num).toDouble()
          : 0.0,
      formattedDayChange: (json['formattedDayChange'] ?? '+₹0').toString(),
      dayChangePercent: (json['dayChangePercent'] is num)
          ? (json['dayChangePercent'] as num).toDouble()
          : 0.0,
      formattedDayChangePercent:
          (json['formattedDayChangePercent'] ?? '+0.00%').toString(),
      dayChangePositive: json['dayChangePositive'] as bool? ?? true,
      investedValue: (json['investedValue'] is num)
          ? (json['investedValue'] as num).toDouble()
          : 0.0,
      formattedInvestedValue:
          (json['formattedInvestedValue'] ?? '₹ 0').toString(),
      unrealizedPnL: (json['unrealizedPnL'] is num)
          ? (json['unrealizedPnL'] as num).toDouble()
          : 0.0,
      formattedUnrealizedPnL:
          (json['formattedUnrealizedPnL'] ?? '+₹0').toString(),
      unrealizedPnLPositive: json['unrealizedPnLPositive'] as bool? ?? true,
      realizedPnL: (json['realizedPnL'] is num)
          ? (json['realizedPnL'] as num).toDouble()
          : 0.0,
      formattedRealizedPnL:
          (json['formattedRealizedPnL'] ?? '+₹0').toString(),
      realizedPnLPositive: json['realizedPnLPositive'] as bool? ?? true,
      pendingActionsCount: (json['pendingActionsCount'] is num)
          ? (json['pendingActionsCount'] as num).toInt()
          : actionsList.length,
      pendingActions: actionsList,
      marketStocks: stocksList,
      topHoldings: holdingsList,
      recentTransactions: txnsList,
    );
  }

  factory MobileDashboardData.fallback({String? name}) {
    return MobileDashboardData(
      greeting: 'Good morning,',
      userName: name ?? 'Member',
      memberId: '',
      platformSubtitle: 'Atirath Group Internal Share Trading Platform',
      totalPortfolioValue: 0.0,
      formattedTotalValue: '₹ 0',
      dayChange: 0.0,
      formattedDayChange: '+₹0',
      dayChangePercent: 0.0,
      formattedDayChangePercent: '+0.00%',
      dayChangePositive: true,
      investedValue: 0.0,
      formattedInvestedValue: '₹ 0',
      unrealizedPnL: 0.0,
      formattedUnrealizedPnL: '+₹0',
      unrealizedPnLPositive: true,
      realizedPnL: 0.0,
      formattedRealizedPnL: '+₹0',
      realizedPnLPositive: true,
      pendingActionsCount: 0,
      pendingActions: const [],
      marketStocks: const [],
      topHoldings: const [],
      recentTransactions: const [],
    );
  }
}
