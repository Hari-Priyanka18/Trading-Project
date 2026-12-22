class TradeHistorySummaryKpis {
  final double totalTradedValue;
  final String formattedTotalTraded;
  final int totalTrades;
  final int executedTrades;
  final int buyTrades;
  final int sellTrades;
  final int settledTrades;
  final int escrowTrades;
  final double realizedPnl;
  final String formattedRealizedPnl;
  final bool realizedPnlPositive;
  final double totalFees;
  final String formattedTotalFees;

  const TradeHistorySummaryKpis({
    required this.totalTradedValue,
    required this.formattedTotalTraded,
    required this.totalTrades,
    required this.executedTrades,
    required this.buyTrades,
    required this.sellTrades,
    required this.settledTrades,
    required this.escrowTrades,
    required this.realizedPnl,
    required this.formattedRealizedPnl,
    required this.realizedPnlPositive,
    required this.totalFees,
    required this.formattedTotalFees,
  });

  factory TradeHistorySummaryKpis.empty() {
    return const TradeHistorySummaryKpis(
      totalTradedValue: 0.0,
      formattedTotalTraded: '₹0',
      totalTrades: 0,
      executedTrades: 0,
      buyTrades: 0,
      sellTrades: 0,
      settledTrades: 0,
      escrowTrades: 0,
      realizedPnl: 0.0,
      formattedRealizedPnl: '₹0',
      realizedPnlPositive: true,
      totalFees: 0.0,
      formattedTotalFees: '₹0',
    );
  }

  factory TradeHistorySummaryKpis.fromJson(Map<String, dynamic> json) {
    final totalTraded = _toDouble(
      json['totalTradedValue'] ??
          json['totalVolume'] ??
          json['totalTraded'] ??
          json['totalValue'] ??
          json['totalAmount'],
    );
    final totalTrades = _toInt(
      json['totalTrades'] ?? json['totalCount'] ?? json['count'],
    );
    final executedTrades = _toInt(
      json['executedTrades'] ??
          json['completedTrades'] ??
          json['settledTrades'] ??
          json['totalTrades'] ??
          json['totalCount'],
    );
    final buyTrades = _toInt(json['buyTrades'] ?? json['buyCount']);
    final sellTrades = _toInt(json['sellTrades'] ?? json['sellCount']);
    final settledTrades = _toInt(json['settledTrades'] ?? json['settledCount']);
    final escrowTrades = _toInt(json['escrowTrades'] ?? json['inEscrowCount'] ?? json['escrowCount']);
    final realizedPnl = _toDouble(json['realizedPnl'] ?? json['realizedPL'] ?? json['netPnl']);
    final totalFees = _toDouble(json['totalFees'] ?? json['totalCharges'] ?? json['fees']);

    final rawFormattedTraded = (json['formattedTotalTraded'] ??
            json['formattedTotalTradedValue'] ??
            json['formattedTotalVolume'] ??
            '')
        .toString()
        .trim();
    final rawFormattedPnl = (json['formattedRealizedPnl'] ??
            json['formattedRealizedPL'] ??
            '')
        .toString()
        .trim();
    final rawFormattedFees = (json['formattedTotalFees'] ??
            json['formattedTotalCharges'] ??
            '')
        .toString()
        .trim();

    return TradeHistorySummaryKpis(
      totalTradedValue: totalTraded,
      formattedTotalTraded:
          rawFormattedTraded.isNotEmpty ? rawFormattedTraded : formatCompactRupees(totalTraded),
      totalTrades: totalTrades > 0 ? totalTrades : executedTrades,
      executedTrades: executedTrades,
      buyTrades: buyTrades,
      sellTrades: sellTrades,
      settledTrades: settledTrades,
      escrowTrades: escrowTrades,
      realizedPnl: realizedPnl,
      formattedRealizedPnl: rawFormattedPnl.isNotEmpty
          ? rawFormattedPnl
          : '${realizedPnl > 0 ? '+' : ''}${formatCompactRupees(realizedPnl)}',
      realizedPnlPositive: json['realizedPnlPositive'] as bool? ?? (realizedPnl >= 0),
      totalFees: totalFees,
      formattedTotalFees:
          rawFormattedFees.isNotEmpty ? rawFormattedFees : formatCompactRupees(totalFees),
    );
  }
}

class TradeHistoryItemModel {
  final String tradeId;
  final String tradeNo;
  final String orderId;
  final String tradeType;
  final String symbol;
  final String companyName;
  final int shares;
  final double price;
  final double totalAmount;
  final String formattedTotal;
  final double netAmount;
  final String formattedNetAmount;
  final String tradeDate;
  final String tradeTime;
  final String settlementDate;
  final String status;
  final String venue;
  final double brokerage;
  final double stt;
  final double stampDuty;
  final double depositoryFee;
  final double gst;
  final double totalCharges;
  final String counterparty;

  const TradeHistoryItemModel({
    required this.tradeId,
    required this.tradeNo,
    required this.orderId,
    required this.tradeType,
    required this.symbol,
    required this.companyName,
    required this.shares,
    required this.price,
    required this.totalAmount,
    required this.formattedTotal,
    required this.netAmount,
    required this.formattedNetAmount,
    required this.tradeDate,
    required this.tradeTime,
    required this.settlementDate,
    required this.status,
    required this.venue,
    required this.brokerage,
    required this.stt,
    required this.stampDuty,
    required this.depositoryFee,
    required this.gst,
    required this.totalCharges,
    required this.counterparty,
  });

  bool get isBuy => tradeType.toUpperCase() == 'BUY';
  bool get isSell => tradeType.toUpperCase() == 'SELL';

  factory TradeHistoryItemModel.fromJson(Map<String, dynamic> json) {
    final rawId = (json['tradeId'] ?? json['id'] ?? '').toString().trim();
    final rawTradeNo = (json['tradeNo'] ??
            json['tradeNumber'] ??
            json['tradeCode'] ??
            json['tradeRef'] ??
            rawId)
        .toString()
        .trim();
    final rawOrderId = (json['orderNo'] ?? json['orderId'] ?? '').toString().trim();
    final rawType = (json['tradeType'] ?? json['side'] ?? json['orderSide'] ?? json['type'] ?? 'BUY')
        .toString()
        .trim()
        .toUpperCase();
    final symbol = (json['symbol'] ?? json['companySymbol'] ?? json['stockSymbol'] ?? json['companyCode'] ?? 'ATG')
        .toString()
        .trim();
    final companyName = (json['companyName'] ?? json['company'] ?? symbol).toString().trim();
    final shares = _toInt(json['quantity'] ?? json['shares'] ?? json['qty']);
    final price = _toDouble(json['price'] ?? json['executionPrice'] ?? json['tradePrice'] ?? json['unitPrice']);
    final gross = _toDouble(
      json['totalAmount'] ?? json['grossAmount'] ?? json['tradeValue'] ?? json['total'] ?? json['amount'],
    );
    final resolvedTotal = gross > 0 ? gross : (shares * price);

    final brokerage = _toDouble(json['brokerage'] ?? json['brokerageFee'] ?? json['transactionFee']);
    final stt = _toDouble(json['stt'] ?? json['sttAmount']);
    final stampDuty = _toDouble(json['stampDuty'] ?? json['stampDutyAmount']);
    final depositoryFee = _toDouble(json['depositoryFee'] ?? json['settlementCharge'] ?? json['dpFee']);
    final gst = _toDouble(json['gst'] ?? json['gstAmount']);
    final rawCharges = _toDouble(json['totalCharges'] ?? json['totalFees'] ?? json['charges']);
    final charges = rawCharges > 0 ? rawCharges : (brokerage + stt + stampDuty + depositoryFee + gst);

    final rawNet = _toDouble(json['netAmount'] ?? json['netSettledAmount']);
    final netAmount = rawNet > 0 ? rawNet : (resolvedTotal + charges);

    final rawFormattedTotal = (json['formattedTotal'] ??
            json['formattedAmount'] ??
            json['formattedTotalAmount'] ??
            '')
        .toString()
        .trim();
    final rawFormattedNet = (json['formattedNetAmount'] ?? '').toString().trim();

    final dateStr = (json['tradeDate'] ??
            json['executedDate'] ??
            json['date'] ??
            json['createdAt'] ??
            '-')
        .toString()
        .trim();
    final timeStr = (json['tradeTime'] ?? json['executedTime'] ?? json['time'] ?? '').toString().trim();
    final settlementStr = (json['settlementDate'] ?? json['settlement'] ?? '').toString().trim();
    final statusStr = (json['statusBadge'] ?? json['status'] ?? 'Settled').toString().trim();
    final venueStr = (json['venue'] ?? json['exchange'] ?? 'Internal Matching Engine').toString().trim();
    final counterpartyStr = (json['counterpartyName'] ??
            json['counterparty'] ??
            json['counterpartyHash'] ??
            json['counterpartyRef'] ??
            '-')
        .toString()
        .trim();

    return TradeHistoryItemModel(
      tradeId: rawId.isNotEmpty ? rawId : rawTradeNo,
      tradeNo: rawTradeNo.isNotEmpty ? rawTradeNo : rawId,
      orderId: rawOrderId,
      tradeType: rawType,
      symbol: symbol,
      companyName: companyName,
      shares: shares,
      price: price,
      totalAmount: resolvedTotal,
      formattedTotal: rawFormattedTotal.isNotEmpty ? rawFormattedTotal : '₹${resolvedTotal.toStringAsFixed(0)}',
      netAmount: netAmount,
      formattedNetAmount: rawFormattedNet.isNotEmpty ? rawFormattedNet : '₹${netAmount.toStringAsFixed(2)}',
      tradeDate: dateStr,
      tradeTime: timeStr,
      settlementDate: settlementStr,
      status: statusStr,
      venue: venueStr,
      brokerage: brokerage,
      stt: stt,
      stampDuty: stampDuty,
      depositoryFee: depositoryFee,
      gst: gst,
      totalCharges: charges,
      counterparty: counterpartyStr,
    );
  }
}

class TradeTimelineStepModel {
  final String title;
  final String description;
  final String timestamp;
  final String status;

  const TradeTimelineStepModel({
    required this.title,
    required this.description,
    required this.timestamp,
    required this.status,
  });

  bool get isCompleted =>
      status.toUpperCase() == 'COMPLETED' ||
      status.toUpperCase() == 'DONE' ||
      status.toUpperCase() == 'SETTLED';

  bool get isInProgress =>
      status.toUpperCase() == 'IN_PROGRESS' ||
      status.toUpperCase() == 'ACTIVE' ||
      status.toUpperCase() == 'PENDING';

  factory TradeTimelineStepModel.fromJson(Map<String, dynamic> json) {
    return TradeTimelineStepModel(
      title: (json['title'] ?? json['stage'] ?? json['step'] ?? json['label'] ?? '').toString().trim(),
      description: (json['description'] ?? json['note'] ?? json['message'] ?? json['subtitle'] ?? '')
          .toString()
          .trim(),
      timestamp: (json['timestamp'] ?? json['completedAt'] ?? json['date'] ?? json['time'] ?? '')
          .toString()
          .trim(),
      status: (json['status'] ?? 'COMPLETED').toString().trim(),
    );
  }
}

class TradeDetailData {
  final TradeHistoryItemModel trade;
  final List<TradeTimelineStepModel> timeline;
  final String agreementNo;
  final String escrowRef;
  final String dematRef;
  final String remarks;

  const TradeDetailData({
    required this.trade,
    required this.timeline,
    required this.agreementNo,
    required this.escrowRef,
    required this.dematRef,
    required this.remarks,
  });

  factory TradeDetailData.fromJson(Map<String, dynamic> json) {
    final tradeMap = (json['trade'] is Map<String, dynamic>)
        ? json['trade'] as Map<String, dynamic>
        : (json['tradeDetails'] is Map<String, dynamic>)
            ? json['tradeDetails'] as Map<String, dynamic>
            : json;

    final rawTimeline = json['timeline'] ??
        json['tradeTimeline'] ??
        json['steps'] ??
        json['events'] ??
        tradeMap['timeline'] ??
        const [];

    final timelineList = <TradeTimelineStepModel>[];
    if (rawTimeline is List) {
      for (final step in rawTimeline) {
        if (step is Map<String, dynamic>) {
          timelineList.add(TradeTimelineStepModel.fromJson(step));
        }
      }
    }

    return TradeDetailData(
      trade: TradeHistoryItemModel.fromJson(tradeMap),
      timeline: timelineList,
      agreementNo: (json['agreementNo'] ?? json['agreementId'] ?? tradeMap['agreementNo'] ?? '').toString().trim(),
      escrowRef: (json['escrowRef'] ?? json['escrowId'] ?? tradeMap['escrowRef'] ?? '').toString().trim(),
      dematRef: (json['dematRef'] ?? json['folioNo'] ?? tradeMap['dematRef'] ?? '').toString().trim(),
      remarks: (json['remarks'] ?? json['notes'] ?? tradeMap['remarks'] ?? '').toString().trim(),
    );
  }
}

class TradeHistoryPagination {
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;

  const TradeHistoryPagination({
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
  });

  factory TradeHistoryPagination.empty({int size = 10}) {
    return TradeHistoryPagination(
      page: 0,
      size: size,
      totalElements: 0,
      totalPages: 1,
      hasNext: false,
      hasPrevious: false,
    );
  }

  factory TradeHistoryPagination.fromJson(Map<String, dynamic> json, {int fallbackCount = 0, int requestedPage = 0, int requestedSize = 10}) {
    final pgMap = (json['pagination'] is Map<String, dynamic>)
        ? json['pagination'] as Map<String, dynamic>
        : json;

    final page = _toInt(pgMap['page'] ?? pgMap['currentPage'] ?? pgMap['number'], defaultValue: requestedPage);
    final size = _toInt(pgMap['size'] ?? pgMap['pageSize'], defaultValue: requestedSize);
    final totalElements = _toInt(
      pgMap['totalElements'] ?? pgMap['totalCount'] ?? pgMap['totalItems'] ?? pgMap['total'],
      defaultValue: fallbackCount,
    );
    final computedPages = size > 0 ? ((totalElements + size - 1) ~/ size) : 1;
    final totalPages = _toInt(pgMap['totalPages'], defaultValue: computedPages < 1 ? 1 : computedPages);
    final hasNext = pgMap['hasNext'] as bool? ??
        (pgMap['last'] is bool ? !(pgMap['last'] as bool) : (page + 1 < totalPages));
    final hasPrevious = pgMap['hasPrevious'] as bool? ??
        (pgMap['first'] is bool ? !(pgMap['first'] as bool) : (page > 0));

    return TradeHistoryPagination(
      page: page,
      size: size,
      totalElements: totalElements,
      totalPages: totalPages < 1 ? 1 : totalPages,
      hasNext: hasNext,
      hasPrevious: hasPrevious,
    );
  }
}

class TradeHistoryPageData {
  final TradeHistorySummaryKpis summaryKpis;
  final List<TradeHistoryItemModel> trades;
  final TradeHistoryPagination pagination;
  final List<String> availableCompanies;

  const TradeHistoryPageData({
    required this.summaryKpis,
    required this.trades,
    required this.pagination,
    this.availableCompanies = const [],
  });

  factory TradeHistoryPageData.empty({int size = 10}) {
    return TradeHistoryPageData(
      summaryKpis: TradeHistorySummaryKpis.empty(),
      trades: const [],
      pagination: TradeHistoryPagination.empty(size: size),
    );
  }

  factory TradeHistoryPageData.fromJson(
    Map<String, dynamic> json, {
    int requestedPage = 0,
    int requestedSize = 10,
  }) {
    final rawTrades = json['trades'] ?? json['content'] ?? json['items'] ?? json['rows'] ?? const [];
    final tradesList = <TradeHistoryItemModel>[];
    if (rawTrades is List) {
      for (final item in rawTrades) {
        if (item is Map<String, dynamic>) {
          tradesList.add(TradeHistoryItemModel.fromJson(item));
        }
      }
    }

    final kpiMap = (json['summaryKpis'] is Map<String, dynamic>)
        ? json['summaryKpis'] as Map<String, dynamic>
        : (json['kpis'] is Map<String, dynamic>)
            ? json['kpis'] as Map<String, dynamic>
            : (json['summary'] is Map<String, dynamic>)
                ? json['summary'] as Map<String, dynamic>
                : <String, dynamic>{};

    final companiesRaw = json['companies'] ?? json['availableCompanies'] ?? const [];
    final companies = <String>[];
    if (companiesRaw is List) {
      for (final c in companiesRaw) {
        final s = c is Map<String, dynamic>
            ? (c['symbol'] ?? c['name'] ?? '').toString().trim()
            : c.toString().trim();
        if (s.isNotEmpty && !companies.contains(s)) {
          companies.add(s);
        }
      }
    }

    return TradeHistoryPageData(
      summaryKpis: kpiMap.isNotEmpty
          ? TradeHistorySummaryKpis.fromJson(kpiMap)
          : TradeHistorySummaryKpis.empty(),
      trades: tradesList,
      pagination: TradeHistoryPagination.fromJson(
        json,
        fallbackCount: tradesList.length,
        requestedPage: requestedPage,
        requestedSize: requestedSize,
      ),
      availableCompanies: companies,
    );
  }
}

class TradeCsvDownloadResult {
  final List<int> bytes;
  final String content;
  final String filename;

  const TradeCsvDownloadResult({
    required this.bytes,
    required this.content,
    required this.filename,
  });
}

int _toInt(dynamic v, {int defaultValue = 0}) {
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim()) ?? defaultValue;
  return defaultValue;
}

double _toDouble(dynamic v, {double defaultValue = 0.0}) {
  if (v is num) return v.toDouble();
  if (v is String) {
    final cleaned = v.replaceAll(',', '').replaceAll('₹', '').trim();
    return double.tryParse(cleaned) ?? defaultValue;
  }
  return defaultValue;
}

String formatCompactRupees(num amount) {
  final isNeg = amount < 0;
  final absVal = amount.abs();
  String formatted;
  if (absVal >= 10000000) {
    formatted = '₹${(absVal / 10000000).toStringAsFixed(2)} Cr';
  } else if (absVal >= 100000) {
    formatted = '₹${(absVal / 100000).toStringAsFixed(2)} L';
  } else if (absVal >= 1000) {
    formatted = '₹${(absVal / 1000).toStringAsFixed(1)}K';
  } else {
    formatted = '₹${absVal.toStringAsFixed(0)}';
  }
  return isNeg ? '-$formatted' : formatted;
}
