import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'stock_model.dart';

class MobileAllocationModel {
  final int? companyId;
  final String label;
  final String name;
  final double pct;
  final Color color;
  final double value;
  final String formattedValue;

  const MobileAllocationModel({
    this.companyId,
    required this.label,
    required this.name,
    required this.pct,
    required this.color,
    required this.value,
    required this.formattedValue,
  });

  factory MobileAllocationModel.fromJson(Map<String, dynamic> json) {
    Color col = AppColors.primaryBlue;
    final hex = (json['colorHex'] ?? '').toString();
    if (hex.startsWith('#') && hex.length == 7) {
      final val = int.tryParse('FF${hex.substring(1)}', radix: 16);
      if (val != null) col = Color(val);
    }
    return MobileAllocationModel(
      companyId: (json['companyId'] is num) ? (json['companyId'] as num).toInt() : null,
      label: (json['label'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      pct: (json['pct'] is num) ? (json['pct'] as num).toDouble() : 0.0,
      color: col,
      value: (json['value'] is num) ? (json['value'] as num).toDouble() : 0.0,
      formattedValue: (json['formattedValue'] ?? '₹0').toString(),
    );
  }

  Map<String, dynamic> toLegacyMap() {
    return {
      'label': label,
      'name': name,
      'pct': pct,
      'color': color,
      'company': name,
      'value': pct,
    };
  }
}

class MobileHoldingDetailModel {
  final int? companyId;
  final String code;
  final String symbol;
  final String name;
  final int shares;
  final int available;
  final int locked;
  final double avgPrice;
  final double currentPrice;
  final double invested;
  final double currentValue;
  final double pl;
  final double plPct;
  final String ownershipPct;
  final bool isPositive;
  final List<double> chartData;

  const MobileHoldingDetailModel({
    this.companyId,
    required this.code,
    required this.symbol,
    required this.name,
    required this.shares,
    required this.available,
    required this.locked,
    required this.avgPrice,
    required this.currentPrice,
    required this.invested,
    required this.currentValue,
    required this.pl,
    required this.plPct,
    required this.ownershipPct,
    required this.isPositive,
    required this.chartData,
  });

  factory MobileHoldingDetailModel.fromJson(Map<String, dynamic> json) {
    final sym = (json['symbol'] ?? json['code'] ?? 'STOCK').toString();
    final cdata = <double>[];
    if (json['chartData'] is List) {
      for (final e in json['chartData']) {
        if (e is num) cdata.add(e.toDouble());
      }
    }

    final plVal = (json['pl'] is num) ? (json['pl'] as num).toDouble() : 0.0;
    return MobileHoldingDetailModel(
      companyId: (json['companyId'] is num) ? (json['companyId'] as num).toInt() : null,
      code: (json['code'] ?? sym).toString(),
      symbol: sym,
      name: (json['name'] ?? sym).toString(),
      shares: (json['shares'] is num) ? (json['shares'] as num).toInt() : 0,
      available: (json['available'] is num) ? (json['available'] as num).toInt() : 0,
      locked: (json['locked'] is num) ? (json['locked'] as num).toInt() : 0,
      avgPrice: (json['avgPrice'] is num) ? (json['avgPrice'] as num).toDouble() : 0.0,
      currentPrice: (json['currentPrice'] is num) ? (json['currentPrice'] as num).toDouble() : 0.0,
      invested: (json['invested'] is num) ? (json['invested'] as num).toDouble() : 0.0,
      currentValue: (json['currentValue'] is num) ? (json['currentValue'] as num).toDouble() : 0.0,
      pl: plVal,
      plPct: (json['plPct'] is num) ? (json['plPct'] as num).toDouble() : 0.0,
      ownershipPct: (json['ownershipPct'] ?? '0.00%').toString(),
      isPositive: json['isPositive'] as bool? ?? (plVal >= 0),
      chartData: cdata,
    );
  }

  Stock get toStock {
    return Stock.fromDto({
      'symbol': symbol,
      'shortCode': code,
      'name': name,
      'price': currentPrice,
      'change': pl,
      'changePercent': plPct,
      'isGainer': isPositive,
    });
  }

  Map<String, dynamic> toLegacyMap() {
    return {
      'code': code,
      'symbol': symbol,
      'name': name,
      'shares': shares,
      'available': available,
      'locked': locked,
      'avgPrice': avgPrice,
      'currentPrice': currentPrice,
      'invested': invested,
      'currentValue': currentValue,
      'pl': pl,
      'plPct': plPct,
      'ownership': ownershipPct,
      'ownershipPct': double.tryParse(ownershipPct.replaceAll('%', '')) ?? 0.0,
      'chartData': chartData,
      'stock': toStock,
    };
  }
}

class MobileOrderRowModel {
  final int orderId;
  final String orderNo;
  final String symbol;
  final String companyName;
  final String orderSide;
  final int quantity;
  final double price;
  final double orderValue;
  final String formattedValue;
  final String placedAt;
  final String status;

  const MobileOrderRowModel({
    required this.orderId,
    required this.orderNo,
    required this.symbol,
    required this.companyName,
    required this.orderSide,
    required this.quantity,
    required this.price,
    required this.orderValue,
    required this.formattedValue,
    required this.placedAt,
    required this.status,
  });

  factory MobileOrderRowModel.fromJson(Map<String, dynamic> json) {
    return MobileOrderRowModel(
      orderId: (json['orderId'] is num)
          ? (json['orderId'] as num).toInt()
          : (int.tryParse(json['orderId']?.toString() ?? '') ?? 0),
      orderNo: (json['orderNo'] ?? json['orderNumber'] ?? json['id'] ?? '').toString(),
      symbol: (json['symbol'] ?? json['company'] ?? 'ATG').toString(),
      companyName: (json['companyName'] ?? json['name'] ?? 'Atirath Group').toString(),
      orderSide: (json['orderSide'] ?? json['side'] ?? json['type'] ?? 'BUY').toString(),
      quantity: (json['quantity'] is num)
          ? (json['quantity'] as num).toInt()
          : (int.tryParse(json['quantity']?.toString() ?? json['qty']?.toString() ?? '') ?? 0),
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : (double.tryParse(json['price']?.toString() ?? '') ?? 0.0),
      orderValue: (json['orderValue'] is num)
          ? (json['orderValue'] as num).toDouble()
          : (double.tryParse(json['orderValue']?.toString() ?? json['total']?.toString() ?? '') ?? 0.0),
      formattedValue: (json['formattedValue'] ?? '₹0').toString(),
      placedAt: (json['placedAt'] ?? json['orderDate'] ?? json['timestamp'] ?? json['date'] ?? '-').toString(),
      status: (json['status'] ?? json['statusBadge'] ?? 'OPEN').toString(),
    );
  }
}

class MobilePortfolioData {
  final int? userId;
  final String userName;
  final String memberId;
  final double totalPortfolioValue;
  final String formattedTotalPortfolioValue;
  final double investedCapital;
  final String formattedInvestedCapital;
  final double unrealizedPL;
  final String formattedUnrealizedPL;
  final bool unrealizedPLPositive;
  final double realizedPL;
  final String formattedRealizedPL;
  final bool realizedPLPositive;
  final double todayChange;
  final String formattedTodayChange;
  final double todayChangePct;
  final String formattedTodayChangePct;
  final bool todayChangePositive;
  final double totalGainLossPct;
  final String formattedTotalGainLossPct;
  final bool totalGainLossPositive;

  final List<MobileAllocationModel> allocations;
  final List<MobileHoldingDetailModel> holdings;
  final List<MobileOrderRowModel> orders;
  final List<double> performanceValues;
  final List<String> performanceLabels;
  final int? holdingsCount;

  double get investedValue => investedCapital;

  const MobilePortfolioData({
    this.userId,
    required this.userName,
    required this.memberId,
    required this.totalPortfolioValue,
    required this.formattedTotalPortfolioValue,
    required this.investedCapital,
    required this.formattedInvestedCapital,
    required this.unrealizedPL,
    required this.formattedUnrealizedPL,
    required this.unrealizedPLPositive,
    required this.realizedPL,
    required this.formattedRealizedPL,
    required this.realizedPLPositive,
    required this.todayChange,
    required this.formattedTodayChange,
    required this.todayChangePct,
    required this.formattedTodayChangePct,
    required this.todayChangePositive,
    required this.totalGainLossPct,
    required this.formattedTotalGainLossPct,
    required this.totalGainLossPositive,
    required this.allocations,
    required this.holdings,
    required this.orders,
    this.performanceValues = const [],
    this.performanceLabels = const [],
    this.holdingsCount,
  });

  factory MobilePortfolioData.fromJson(Map<String, dynamic> json) {
    final allocList = <MobileAllocationModel>[];
    if (json['allocations'] is List) {
      for (final a in json['allocations']) {
        if (a is Map<String, dynamic>) {
          allocList.add(MobileAllocationModel.fromJson(a));
        }
      }
    }

    final holdList = <MobileHoldingDetailModel>[];
    if (json['holdings'] is List) {
      for (final h in json['holdings']) {
        if (h is Map<String, dynamic>) {
          holdList.add(MobileHoldingDetailModel.fromJson(h));
        }
      }
    }

    final ordList = <MobileOrderRowModel>[];
    final rawOrders = json['orders'] ?? json['recentOrders'] ?? json['myOrders'] ?? json['orderList'];
    if (rawOrders is List) {
      for (final o in rawOrders) {
        if (o is Map<String, dynamic>) {
          ordList.add(MobileOrderRowModel.fromJson(o));
        }
      }
    }

    final perfValues = <double>[];
    final perfLabels = <String>[];
    final rawPerf = json['performanceHistory'] ??
        json['performanceData'] ??
        json['monthlyPerformance'] ??
        json['portfolioHistory'] ??
        json['performanceChart'] ??
        json['chartData'];
    if (rawPerf is List) {
      for (final item in rawPerf) {
        if (item is num) {
          perfValues.add(item.toDouble());
        } else if (item is Map<String, dynamic>) {
          final v = item['value'] ??
              item['amount'] ??
              item['totalValue'] ??
              item['portfolioValue'] ??
              item['price'] ??
              item['close'] ??
              item['y'];
          if (v is num) {
            perfValues.add(v.toDouble());
            final lbl = item['label'] ?? item['month'] ?? item['date'] ?? item['period'] ?? item['x'];
            if (lbl != null) {
              perfLabels.add(lbl.toString());
            }
          }
        }
      }
    }
    if (perfLabels.isEmpty) {
      final rawLabels = json['performanceLabels'] ?? json['months'] ?? json['labels'];
      if (rawLabels is List) {
        for (final lbl in rawLabels) {
          perfLabels.add(lbl.toString());
        }
      }
    }

    final rawCount = json['holdingsCount'] ?? json['totalHoldings'];

    return MobilePortfolioData(
      userId: (json['userId'] is num) ? (json['userId'] as num).toInt() : null,
      userName: (json['userName'] ?? 'Member').toString(),
      memberId: (json['memberId'] ?? 'ATG22').toString(),
      totalPortfolioValue: (json['totalPortfolioValue'] is num) ? (json['totalPortfolioValue'] as num).toDouble() : 0.0,
      formattedTotalPortfolioValue: (json['formattedTotalPortfolioValue'] ?? '₹ 0').toString(),
      investedCapital: (json['investedCapital'] is num) ? (json['investedCapital'] as num).toDouble() : 0.0,
      formattedInvestedCapital: (json['formattedInvestedCapital'] ?? '₹ 0').toString(),
      unrealizedPL: (json['unrealizedPL'] is num) ? (json['unrealizedPL'] as num).toDouble() : 0.0,
      formattedUnrealizedPL: (json['formattedUnrealizedPL'] ?? '+₹0').toString(),
      unrealizedPLPositive: json['unrealizedPLPositive'] as bool? ?? true,
      realizedPL: (json['realizedPL'] is num) ? (json['realizedPL'] as num).toDouble() : 0.0,
      formattedRealizedPL: (json['formattedRealizedPL'] ?? '+₹0').toString(),
      realizedPLPositive: json['realizedPLPositive'] as bool? ?? true,
      todayChange: (json['todayChange'] is num) ? (json['todayChange'] as num).toDouble() : 0.0,
      formattedTodayChange: (json['formattedTodayChange'] ?? '+₹0').toString(),
      todayChangePct: (json['todayChangePct'] is num) ? (json['todayChangePct'] as num).toDouble() : 0.0,
      formattedTodayChangePct: (json['formattedTodayChangePct'] ?? '+0.00%').toString(),
      todayChangePositive: json['todayChangePositive'] as bool? ?? true,
      totalGainLossPct: (json['totalGainLossPct'] is num) ? (json['totalGainLossPct'] as num).toDouble() : 0.0,
      formattedTotalGainLossPct: (json['formattedTotalGainLossPct'] ?? '+0.00%').toString(),
      totalGainLossPositive: json['totalGainLossPositive'] as bool? ?? true,
      allocations: allocList,
      holdings: holdList,
      orders: ordList,
      performanceValues: perfValues,
      performanceLabels: perfLabels,
      holdingsCount: (rawCount is num) ? rawCount.toInt() : null,
    );
  }

  factory MobilePortfolioData.empty({String? name}) {
    return MobilePortfolioData(
      userName: name ?? 'Member',
      memberId: 'ATG22',
      totalPortfolioValue: 0.0,
      formattedTotalPortfolioValue: '₹ 0',
      investedCapital: 0.0,
      formattedInvestedCapital: '₹ 0',
      unrealizedPL: 0.0,
      formattedUnrealizedPL: '+₹0',
      unrealizedPLPositive: true,
      realizedPL: 0.0,
      formattedRealizedPL: '+₹0',
      realizedPLPositive: true,
      todayChange: 0.0,
      formattedTodayChange: '+₹0',
      todayChangePct: 0.0,
      formattedTodayChangePct: '+0.00%',
      todayChangePositive: true,
      totalGainLossPct: 0.0,
      formattedTotalGainLossPct: '+0.00%',
      totalGainLossPositive: true,
      allocations: const [],
      holdings: const [],
      orders: const [],
      performanceValues: const [],
      performanceLabels: const [],
      holdingsCount: null,
    );
  }
}
