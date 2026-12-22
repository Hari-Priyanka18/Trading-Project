import 'package:flutter/material.dart';
import 'package:traders/core/app_colors.dart';

class OrderBookEntry {
  final double price;
  final int quantity;
  final int ordersCount;

  const OrderBookEntry({
    required this.price,
    required this.quantity,
    this.ordersCount = 1,
  });
}

class QuarterlyFinancial {
  final String quarter;
  final double revenueCr;
  final double netProfitCr;
  final double ebitdaMargin;

  const QuarterlyFinancial({
    required this.quarter,
    required this.revenueCr,
    required this.netProfitCr,
    required this.ebitdaMargin,
  });
}

class ShareholdingItem {
  final String category;
  final double percentage;

  const ShareholdingItem({
    required this.category,
    required this.percentage,
  });
}

class RecentTradeItem {
  final String time;
  final bool isBuy;
  final double price;
  final int quantity;

  const RecentTradeItem({
    required this.time,
    required this.isBuy,
    required this.price,
    required this.quantity,
  });
}

class CompanyDocumentItem {
  final int? documentId;
  final String title;
  final String size;
  final String date;
  final String? category;
  final String? fileUrl;
  final bool isVerified;

  const CompanyDocumentItem({
    this.documentId,
    required this.title,
    required this.size,
    required this.date,
    this.category,
    this.fileUrl,
    this.isVerified = true,
  });

  factory CompanyDocumentItem.fromJson(Map<String, dynamic> json) {
    return CompanyDocumentItem(
      documentId: (json['documentId'] as num?)?.toInt(),
      title: (json['documentName'] ?? json['title'] ?? 'Document').toString(),
      size: (json['formattedFileSize'] ?? json['size'] ?? '').toString(),
      date: (json['periodDate'] ?? json['date'] ?? '').toString(),
      category: json['category']?.toString(),
      fileUrl: json['fileUrl']?.toString(),
      isVerified: json['isVerified'] as bool? ?? true,
    );
  }
}

class AnnualFinancialItem {
  final String financialYear;
  final double revenueCr;
  final double netProfitCr;
  final double ebitdaMargin;
  final double eps;
  final double peRatio;
  final double roe;

  const AnnualFinancialItem({
    required this.financialYear,
    required this.revenueCr,
    required this.netProfitCr,
    required this.ebitdaMargin,
    required this.eps,
    required this.peRatio,
    required this.roe,
  });

  factory AnnualFinancialItem.fromJson(Map<String, dynamic> json) {
    return AnnualFinancialItem(
      financialYear: (json['financialYear'] ?? '').toString(),
      revenueCr: (json['revenue'] as num?)?.toDouble() ?? 0.0,
      netProfitCr: (json['netProfit'] as num?)?.toDouble() ?? 0.0,
      ebitdaMargin: (json['ebitdaMargin'] as num?)?.toDouble() ?? 0.0,
      eps: (json['eps'] as num?)?.toDouble() ?? 0.0,
      peRatio: (json['peRatio'] as num?)?.toDouble() ?? 0.0,
      roe: (json['roe'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PriceCandle {
  final DateTime? time;
  final double open;
  final double high;
  final double low;
  final double close;
  final int volume;

  const PriceCandle({
    this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
  });

  factory PriceCandle.fromJson(Map<String, dynamic> json) {
    DateTime? parsedTime;
    if (json['priceTime'] != null) {
      parsedTime = DateTime.tryParse(json['priceTime'].toString());
    }
    return PriceCandle(
      time: parsedTime,
      open: (json['openPrice'] as num?)?.toDouble() ?? 0.0,
      high: (json['highPrice'] as num?)?.toDouble() ?? 0.0,
      low: (json['lowPrice'] as num?)?.toDouble() ?? 0.0,
      close: (json['closePrice'] as num?)?.toDouble() ?? 0.0,
      volume: (json['volumeShares'] as num?)?.toInt() ?? 0,
    );
  }
}

class MobileMarketOverviewData {
  final double totalMarketCapCr;
  final String formattedTotalMarketCap;
  final int todayVolumeShares;
  final String formattedTodayVolume;
  final int advancesCount;
  final int declinesCount;
  final String marketSentiment;
  final Stock? topGainer;
  final Stock? topDecliner;
  final int buyOrdersCount;
  final String buyOrdersChangeText;
  final int sellOrdersCount;
  final String sellOrdersChangeText;
  final int tradesExecutedCount;
  final String tradesChangeText;
  final int totalVolumeShares;
  final String volumeChangeText;
  final double totalTurnover;
  final String formattedTotalTurnover;
  final String turnoverChangeText;
  final String marketStatus;
  final String marketHours;
  final Map<String, List<double>> performanceSeries;
  final List<String> performanceXLabels;
  final List<Stock> companies;

  const MobileMarketOverviewData({
    required this.totalMarketCapCr,
    required this.formattedTotalMarketCap,
    required this.todayVolumeShares,
    required this.formattedTodayVolume,
    required this.advancesCount,
    required this.declinesCount,
    required this.marketSentiment,
    this.topGainer,
    this.topDecliner,
    required this.buyOrdersCount,
    required this.buyOrdersChangeText,
    required this.sellOrdersCount,
    required this.sellOrdersChangeText,
    required this.tradesExecutedCount,
    required this.tradesChangeText,
    required this.totalVolumeShares,
    required this.volumeChangeText,
    required this.totalTurnover,
    required this.formattedTotalTurnover,
    required this.turnoverChangeText,
    required this.marketStatus,
    required this.marketHours,
    required this.performanceSeries,
    required this.performanceXLabels,
    required this.companies,
  });

  factory MobileMarketOverviewData.fromJson(Map<String, dynamic> json) {
    Stock? gainer;
    if (json['topGainer'] is Map<String, dynamic>) {
      gainer = Stock.fromDto(json['topGainer'] as Map<String, dynamic>);
    }
    Stock? decliner;
    final rawDecliner = json['topDecliner'] ?? json['topLoser'];
    if (rawDecliner is Map<String, dynamic>) {
      decliner = Stock.fromDto(rawDecliner);
    }

    final rawCompanies = json['companies'] as List? ?? [];
    final comps = rawCompanies
        .whereType<Map<String, dynamic>>()
        .map((c) => Stock.fromDto(c))
        .toList();

    final rawSeries = json['performanceSeries'] as Map<String, dynamic>? ?? {};
    final seriesMap = <String, List<double>>{};
    rawSeries.forEach((k, v) {
      if (v is List) {
        seriesMap[k] = v.map((p) => (p is num) ? p.toDouble() : 0.0).toList();
      }
    });

    final xLabels = (json['performanceXLabels'] as List? ?? const [])
        .map((e) => e.toString())
        .toList();

    return MobileMarketOverviewData(
      totalMarketCapCr: (json['totalMarketCapCr'] as num?)?.toDouble() ?? 0.0,
      formattedTotalMarketCap: (json['formattedTotalMarketCap'] ?? '₹0 Cr').toString(),
      todayVolumeShares: (json['todayVolumeShares'] as num?)?.toInt() ?? 0,
      formattedTodayVolume: (json['formattedTodayVolume'] ?? '0').toString(),
      advancesCount: (json['advancesCount'] as num?)?.toInt() ?? 0,
      declinesCount: (json['declinesCount'] as num?)?.toInt() ?? 0,
      marketSentiment: (json['marketSentiment'] ?? '0/0 ↑').toString(),
      topGainer: gainer,
      topDecliner: decliner,
      buyOrdersCount: (json['buyOrdersCount'] as num?)?.toInt() ?? 0,
      buyOrdersChangeText: (json['buyOrdersChangeText'] ?? '↑ 0%').toString(),
      sellOrdersCount: (json['sellOrdersCount'] as num?)?.toInt() ?? 0,
      sellOrdersChangeText: (json['sellOrdersChangeText'] ?? '↑ 0%').toString(),
      tradesExecutedCount: (json['tradesExecutedCount'] as num?)?.toInt() ?? 0,
      tradesChangeText: (json['tradesChangeText'] ?? '↑ 0%').toString(),
      totalVolumeShares: (json['totalVolumeShares'] as num?)?.toInt() ?? 0,
      volumeChangeText: (json['volumeChangeText'] ?? '↑ 0%').toString(),
      totalTurnover: (json['totalTurnover'] as num?)?.toDouble() ?? 0.0,
      formattedTotalTurnover: (json['formattedTotalTurnover'] ?? '0').toString(),
      turnoverChangeText: (json['turnoverChangeText'] ?? '↑ 0%').toString(),
      marketStatus: (json['marketStatus'] ?? 'OPEN').toString(),
      marketHours: (json['marketHours'] ?? '09:00 AM - 05:00 PM').toString(),
      performanceSeries: seriesMap,
      performanceXLabels: xLabels,
      companies: comps,
    );
  }

  factory MobileMarketOverviewData.empty() {
    return const MobileMarketOverviewData(
      totalMarketCapCr: 0.0,
      formattedTotalMarketCap: '₹0 Cr',
      todayVolumeShares: 0,
      formattedTodayVolume: '0',
      advancesCount: 0,
      declinesCount: 0,
      marketSentiment: '0/0',
      buyOrdersCount: 0,
      buyOrdersChangeText: '',
      sellOrdersCount: 0,
      sellOrdersChangeText: '',
      tradesExecutedCount: 0,
      tradesChangeText: '',
      totalVolumeShares: 0,
      volumeChangeText: '',
      totalTurnover: 0.0,
      formattedTotalTurnover: '0',
      turnoverChangeText: '',
      marketStatus: 'CLOSED',
      marketHours: '09:00 AM - 05:00 PM',
      performanceSeries: {},
      performanceXLabels: [],
      companies: [],
    );
  }
}

class CompanyDocumentCategory {
  final String category;
  final List<CompanyDocumentItem> items;

  const CompanyDocumentCategory({
    required this.category,
    required this.items,
  });
}

class Stock {
  final int? companyId;
  final String symbol;
  final String shortCode;
  final String name;
  final String sector;
  final double price;
  final double change;
  final double changePercent;
  final bool isGainer;
  final double high52;
  final double low52;
  final double marketCapCr;
  final double peRatio;
  final double eps;
  final double dividendYield;
  final double roe;
  final double bookValue;
  final double faceValue;
  final double debtToEquity;
  final int volume;
  final String description;
  final String ceo;
  final String headOffice;
  final int incorporatedYear;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final List<double> pricePoints1D;
  final List<double> pricePoints1W;
  final List<double> pricePoints1M;
  final List<double> pricePoints1Y;
  final List<OrderBookEntry> bids;
  final List<OrderBookEntry> asks;
  final List<QuarterlyFinancial> quarterlyFinancials;
  final List<AnnualFinancialItem> annualFinancials;
  final List<ShareholdingItem> shareholding;
  final List<RecentTradeItem>? customRecentTrades;
  final List<CompanyDocumentCategory>? customDocumentCategories;
  final List<String> highlights;
  final double? dayHighValue;
  final double? dayLowValue;
  final double? dayOpenValue;

  const Stock({
    this.companyId,
    required this.symbol,
    required this.shortCode,
    required this.name,
    required this.sector,
    required this.price,
    required this.change,
    required this.changePercent,
    required this.isGainer,
    required this.high52,
    required this.low52,
    required this.marketCapCr,
    required this.peRatio,
    required this.eps,
    required this.dividendYield,
    required this.roe,
    required this.bookValue,
    required this.faceValue,
    required this.debtToEquity,
    required this.volume,
    required this.description,
    required this.ceo,
    required this.headOffice,
    required this.incorporatedYear,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.pricePoints1D,
    required this.pricePoints1W,
    required this.pricePoints1M,
    required this.pricePoints1Y,
    required this.bids,
    required this.asks,
    required this.quarterlyFinancials,
    this.annualFinancials = const [],
    required this.shareholding,
    this.customRecentTrades,
    this.customDocumentCategories,
    this.highlights = const [],
    this.dayHighValue,
    this.dayLowValue,
    this.dayOpenValue,
  });

  factory Stock.empty() {
    return const Stock(
      symbol: '',
      shortCode: '',
      name: '',
      sector: '',
      price: 0.0,
      change: 0.0,
      changePercent: 0.0,
      isGainer: true,
      high52: 0.0,
      low52: 0.0,
      marketCapCr: 0.0,
      peRatio: 0.0,
      eps: 0.0,
      dividendYield: 0.0,
      roe: 0.0,
      bookValue: 0.0,
      faceValue: 0.0,
      debtToEquity: 0.0,
      volume: 0,
      description: '',
      ceo: '',
      headOffice: '',
      incorporatedYear: 0,
      icon: Icons.business_rounded,
      iconColor: AppColors.primaryBlue,
      iconBgColor: AppColors.metricCardBgBlue,
      pricePoints1D: [],
      pricePoints1W: [],
      pricePoints1M: [],
      pricePoints1Y: [],
      bids: [],
      asks: [],
      quarterlyFinancials: [],
      shareholding: [],
    );
  }

  factory Stock.fromDto(Map<String, dynamic> json) {
    final symbol = (json['symbol'] ?? json['shortCode'] ?? '').toString();
    final shortCode = (json['shortCode'] ?? symbol).toString();
    final name = (json['name'] ?? json['companyName'] ?? symbol).toString();
    final sector = (json['sector'] ?? '').toString();
    final price = (json['price'] is num) ? (json['price'] as num).toDouble() : 0.0;
    final change = (json['change'] is num) ? (json['change'] as num).toDouble() : 0.0;
    final changePercent = (json['changePercent'] is num) ? (json['changePercent'] as num).toDouble() : 0.0;
    final isGainer = json['isGainer'] as bool? ?? (change >= 0);
    final volume = (json['volume'] is num) ? (json['volume'] as num).toInt() : 0;

    final high52 = (json['high52'] is num) ? (json['high52'] as num).toDouble() : 0.0;
    final low52 = (json['low52'] is num) ? (json['low52'] as num).toDouble() : 0.0;
    final marketCapCr = (json['marketCapCr'] is num) ? (json['marketCapCr'] as num).toDouble() : 0.0;
    final peRatio = (json['peRatio'] is num) ? (json['peRatio'] as num).toDouble() : 0.0;
    final eps = (json['eps'] is num) ? (json['eps'] as num).toDouble() : 0.0;
    final dividendYield = (json['dividendYield'] is num) ? (json['dividendYield'] as num).toDouble() : 0.0;
    final roe = (json['roe'] is num) ? (json['roe'] as num).toDouble() : 0.0;
    final bookValue = (json['bookValue'] is num) ? (json['bookValue'] as num).toDouble() : 0.0;
    final faceValue = (json['faceValue'] is num) ? (json['faceValue'] as num).toDouble() : 0.0;
    final debtToEquity = (json['debtToEquity'] is num) ? (json['debtToEquity'] as num).toDouble() : 0.0;
    final description = (json['description'] ?? '').toString();
    final ceo = (json['ceo'] ?? '').toString();
    final headOffice = (json['headOffice'] ?? '').toString();
    final incorporatedYear = (json['incorporatedYear'] is num) ? (json['incorporatedYear'] as num).toInt() : 0;

    // Parse Bids & Asks
    final rawBids = json['bids'] as List? ?? [];
    final bidsList = rawBids.whereType<Map<String, dynamic>>().map((b) => OrderBookEntry(
      price: (b['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (b['quantity'] as num?)?.toInt() ?? 0,
      ordersCount: (b['ordersCount'] as num?)?.toInt() ?? 1,
    )).toList();

    final rawAsks = json['asks'] as List? ?? [];
    final asksList = rawAsks.whereType<Map<String, dynamic>>().map((a) => OrderBookEntry(
      price: (a['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (a['quantity'] as num?)?.toInt() ?? 0,
      ordersCount: (a['ordersCount'] as num?)?.toInt() ?? 1,
    )).toList();

    // Parse Financials
    final rawQuarterlies = json['quarterlyFinancials'] as List? ?? [];
    final quarterliesList = rawQuarterlies.whereType<Map<String, dynamic>>().map((q) => QuarterlyFinancial(
      quarter: (q['quarter'] ?? '').toString(),
      revenueCr: (q['revenueCr'] as num?)?.toDouble() ?? 0.0,
      netProfitCr: (q['netProfitCr'] as num?)?.toDouble() ?? 0.0,
      ebitdaMargin: (q['ebitdaMargin'] as num?)?.toDouble() ?? 0.0,
    )).toList();

    final rawAnnuals = json['annualFinancials'] as List? ?? [];
    final annualsList = rawAnnuals.whereType<Map<String, dynamic>>().map((a) => AnnualFinancialItem.fromJson(a)).toList();

    // Parse Shareholding
    final rawShareholding = json['shareholding'] as List? ?? [];
    final shareholdingList = rawShareholding.whereType<Map<String, dynamic>>().map((s) => ShareholdingItem(
      category: (s['category'] ?? '').toString(),
      percentage: (s['percentage'] as num?)?.toDouble() ?? 0.0,
    )).toList();

    // Parse Recent Trades
    final rawTrades = json['recentTrades'] as List? ?? [];
    final tradesList = rawTrades.whereType<Map<String, dynamic>>().map((t) => RecentTradeItem(
      time: (t['time'] ?? '').toString(),
      isBuy: t['isBuy'] as bool? ?? true,
      price: (t['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (t['quantity'] as num?)?.toInt() ?? 0,
    )).toList();

    // Parse Documents grouped by Category
    final rawDocs = json['documents'] as List? ?? [];
    final Map<String, List<CompanyDocumentItem>> groupedDocs = {};
    for (final d in rawDocs) {
      if (d is Map<String, dynamic>) {
        final docItem = CompanyDocumentItem.fromJson(d);
        final cat = docItem.category ?? 'General Disclosures';
        groupedDocs.putIfAbsent(cat, () => []).add(docItem);
      }
    }
    final docCategories = groupedDocs.entries
        .map((e) => CompanyDocumentCategory(category: e.key, items: e.value))
        .toList();

    // Parse Highlights
    final rawHighlights = json['highlights'] as List? ?? [];
    final highlightsList = rawHighlights.map((h) => h.toString()).toList();

    // Parse Price Points
    List<double> parsePoints(dynamic raw) {
      if (raw is List) {
        return raw.map((p) => (p is num) ? p.toDouble() : 0.0).toList();
      }
      return const [];
    }

    final p1d = parsePoints(json['pricePoints1D']);
    final p1w = parsePoints(json['pricePoints1W']);
    final p1m = parsePoints(json['pricePoints1M']);
    final p1y = parsePoints(json['pricePoints1Y']);

    // Iconic styling per stock symbol or sector
    IconData icon = Icons.business_rounded;
    Color iconColor = AppColors.primaryBlue;
    Color iconBgColor = AppColors.metricCardBgBlue;

    final symUpper = symbol.toUpperCase();
    if (symUpper.contains('ATG-H') || symUpper.contains('AHIL')) {
      icon = Icons.eco_rounded;
      iconColor = AppColors.stockGreen;
      iconBgColor = AppColors.stockGreenLight;
    } else if (symUpper.contains('ATG-T') || symUpper.contains('ATTL')) {
      icon = Icons.memory_rounded;
      iconColor = AppColors.primaryBlue;
      iconBgColor = AppColors.metricCardBgBlue;
    } else if (symUpper.contains('ATG-E') || symUpper.contains('FVTPL') || symUpper.contains('ARE')) {
      icon = Icons.agriculture_rounded;
      iconColor = const Color(0xFF10B981);
      iconBgColor = const Color(0xFFD1FAE5);
    } else if (symUpper.contains('ATG-F') || symUpper.contains('SIEA') || symUpper.contains('AFC')) {
      icon = Icons.account_balance_rounded;
      iconColor = const Color(0xFF8B5CF6);
      iconBgColor = const Color(0xFFEDE9FE);
    } else if (symUpper.contains('ATG-L') || symUpper.contains('GEML')) {
      icon = Icons.shopping_bag_rounded;
      iconColor = const Color(0xFFF59E0B);
      iconBgColor = const Color(0xFFFEF3C7);
    } else if (symUpper.contains('ATG-R') || symUpper.contains('TEBPL')) {
      icon = Icons.apartment_rounded;
      iconColor = const Color(0xFF06B6D4);
      iconBgColor = const Color(0xFFCFFAFE);
    }

    return Stock(
      companyId: (json['companyId'] as num?)?.toInt(),
      symbol: symbol,
      shortCode: shortCode,
      name: name,
      sector: sector,
      price: price,
      change: change,
      changePercent: changePercent,
      isGainer: isGainer,
      high52: high52,
      low52: low52,
      marketCapCr: marketCapCr,
      peRatio: peRatio,
      eps: eps,
      dividendYield: dividendYield,
      roe: roe,
      bookValue: bookValue,
      faceValue: faceValue,
      debtToEquity: debtToEquity,
      volume: volume,
      description: description,
      ceo: ceo,
      headOffice: headOffice,
      incorporatedYear: incorporatedYear,
      icon: icon,
      iconColor: iconColor,
      iconBgColor: iconBgColor,
      pricePoints1D: p1d,
      pricePoints1W: p1w,
      pricePoints1M: p1m,
      pricePoints1Y: p1y,
      bids: bidsList,
      asks: asksList,
      quarterlyFinancials: quarterliesList,
      annualFinancials: annualsList,
      shareholding: shareholdingList,
      customRecentTrades: tradesList.isNotEmpty ? tradesList : null,
      customDocumentCategories: docCategories.isNotEmpty ? docCategories : null,
      highlights: highlightsList,
      dayHighValue: (json['dayHigh'] as num?)?.toDouble(),
      dayLowValue: (json['dayLow'] as num?)?.toDouble(),
      dayOpenValue: (json['openPrice'] as num?)?.toDouble(),
    );
  }

  double get dayHigh => dayHighValue ?? price;
  double get dayLow => dayLowValue ?? price;
  double get dayOpen => dayOpenValue ?? (price - change);

  List<RecentTradeItem> get recentTrades => customRecentTrades ?? const [];
  List<CompanyDocumentCategory> get documentCategories => customDocumentCategories ?? const [];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Stock &&
          runtimeType == other.runtimeType &&
          symbol.toUpperCase() == other.symbol.toUpperCase();

  @override
  int get hashCode => symbol.toUpperCase().hashCode;
}
