import 'stock_model.dart';

class MobileTradeTerminalData {
  final int? companyId;
  final String symbol;
  final String shortCode;
  final String companyName;
  final String sector;
  final double currentPrice;
  final double priceChange;
  final double priceChangePercent;
  final bool isGainer;
  final double openPrice;
  final double dayHigh;
  final double dayLow;
  final double availableCash;
  final int availableShares;
  final List<OrderBookEntry> bids;
  final List<OrderBookEntry> asks;

  const MobileTradeTerminalData({
    this.companyId,
    required this.symbol,
    required this.shortCode,
    required this.companyName,
    required this.sector,
    required this.currentPrice,
    required this.priceChange,
    required this.priceChangePercent,
    required this.isGainer,
    required this.openPrice,
    required this.dayHigh,
    required this.dayLow,
    required this.availableCash,
    required this.availableShares,
    required this.bids,
    required this.asks,
  });

  factory MobileTradeTerminalData.fromJson(Map<String, dynamic> json) {
    final rawBids = json['bids'] as List? ?? [];
    final bidsList = rawBids.whereType<Map<String, dynamic>>().map((b) => OrderBookEntry(
      price: (b['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (b['quantity'] as num?)?.toInt() ?? 0,
      ordersCount: 1,
    )).toList();

    final rawAsks = json['asks'] as List? ?? [];
    final asksList = rawAsks.whereType<Map<String, dynamic>>().map((a) => OrderBookEntry(
      price: (a['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (a['quantity'] as num?)?.toInt() ?? 0,
      ordersCount: 1,
    )).toList();

    return MobileTradeTerminalData(
      companyId: (json['companyId'] as num?)?.toInt(),
      symbol: (json['symbol'] ?? '').toString(),
      shortCode: (json['shortCode'] ?? '').toString(),
      companyName: (json['companyName'] ?? '').toString(),
      sector: (json['sector'] ?? '').toString(),
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0.0,
      priceChange: (json['priceChange'] as num?)?.toDouble() ?? 0.0,
      priceChangePercent: (json['priceChangePercent'] as num?)?.toDouble() ?? 0.0,
      isGainer: json['isGainer'] as bool? ?? true,
      openPrice: (json['openPrice'] as num?)?.toDouble() ?? 0.0,
      dayHigh: (json['dayHigh'] as num?)?.toDouble() ?? 0.0,
      dayLow: (json['dayLow'] as num?)?.toDouble() ?? 0.0,
      availableCash: (json['availableCash'] as num?)?.toDouble() ?? 0.0,
      availableShares: (json['availableShares'] as num?)?.toInt() ?? 0,
      bids: bidsList,
      asks: asksList,
    );
  }
}

class MobileOrderConfirmationData {
  final int orderId;
  final String orderNo;
  final String? tradeId;
  final String symbol;
  final String companyName;
  final String side;
  final String orderTypeDisplay;
  final int quantity;
  final double price;
  final double orderValue;
  final double totalCharges;
  final double totalAmount;
  final String status;
  final String message;

  const MobileOrderConfirmationData({
    required this.orderId,
    required this.orderNo,
    this.tradeId,
    required this.symbol,
    required this.companyName,
    required this.side,
    required this.orderTypeDisplay,
    required this.quantity,
    required this.price,
    required this.orderValue,
    required this.totalCharges,
    required this.totalAmount,
    required this.status,
    required this.message,
  });

  factory MobileOrderConfirmationData.fromJson(Map<String, dynamic> json) {
    return MobileOrderConfirmationData(
      orderId: (json['orderId'] as num?)?.toInt() ?? 0,
      orderNo: (json['orderNo'] ?? '').toString(),
      tradeId: json['tradeId']?.toString(),
      symbol: (json['symbol'] ?? '').toString(),
      companyName: (json['companyName'] ?? '').toString(),
      side: (json['side'] ?? 'BUY').toString(),
      orderTypeDisplay: (json['orderTypeDisplay'] ?? 'Limit Order').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      orderValue: (json['orderValue'] as num?)?.toDouble() ?? 0.0,
      totalCharges: (json['totalCharges'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: (json['status'] ?? 'IN_ESCROW').toString(),
      message: (json['message'] ?? 'Order placed successfully').toString(),
    );
  }
}

class MobileLifecycleStep {
  final int stepNumber;
  final String title;
  final String status;
  final String timestamp;
  final String note;

  const MobileLifecycleStep({
    required this.stepNumber,
    required this.title,
    required this.status,
    required this.timestamp,
    required this.note,
  });

  factory MobileLifecycleStep.fromJson(Map<String, dynamic> json) {
    return MobileLifecycleStep(
      stepNumber: (json['stepNumber'] as num?)?.toInt() ?? 1,
      title: (json['title'] ?? '').toString(),
      status: (json['status'] ?? 'PENDING').toString(),
      timestamp: (json['timestamp'] ?? '-').toString(),
      note: (json['note'] ?? '').toString(),
    );
  }
}

class MobileEscrowSummary {
  final String referenceNo;
  final double amountBlocked;
  final String amountBlockedFormatted;
  final String blockedDateFormatted;
  final String bankPartner;
  final String statusBadge;

  const MobileEscrowSummary({
    required this.referenceNo,
    required this.amountBlocked,
    required this.amountBlockedFormatted,
    required this.blockedDateFormatted,
    required this.bankPartner,
    required this.statusBadge,
  });

  factory MobileEscrowSummary.fromJson(Map<String, dynamic> json) {
    return MobileEscrowSummary(
      referenceNo: (json['referenceNo'] ?? '').toString(),
      amountBlocked: (json['amountBlocked'] as num?)?.toDouble() ?? 0.0,
      amountBlockedFormatted: (json['amountBlockedFormatted'] ?? '').toString(),
      blockedDateFormatted: (json['blockedDateFormatted'] ?? '').toString(),
      bankPartner: (json['bankPartner'] ?? '').toString(),
      statusBadge: (json['statusBadge'] ?? '').toString(),
    );
  }
}

class MobileOrderLifecycleData {
  final int orderId;
  final String orderNo;
  final String orderDateFormatted;
  final int companyId;
  final String companyName;
  final String symbol;
  final String side;
  final String sideBadge;
  final String orderTypeDisplay;
  final int quantity;
  final double price;
  final double orderValue;
  final double totalAmount;
  final String validity;
  final String currentStatus;
  final String currentStatusTitle;
  final String currentStatusDescription;
  final String estimatedCompletion;
  final int currentStepIndex;
  final int totalSteps;
  final List<MobileLifecycleStep> steps;
  final MobileEscrowSummary? escrow;
  final String counterpartyName;
  final String counterpartyType;
  final bool canCancel;
  final bool canModify;

  const MobileOrderLifecycleData({
    required this.orderId,
    required this.orderNo,
    required this.orderDateFormatted,
    required this.companyId,
    required this.companyName,
    required this.symbol,
    required this.side,
    required this.sideBadge,
    required this.orderTypeDisplay,
    required this.quantity,
    required this.price,
    required this.orderValue,
    required this.totalAmount,
    required this.validity,
    required this.currentStatus,
    required this.currentStatusTitle,
    required this.currentStatusDescription,
    required this.estimatedCompletion,
    required this.currentStepIndex,
    required this.totalSteps,
    required this.steps,
    this.escrow,
    required this.counterpartyName,
    required this.counterpartyType,
    required this.canCancel,
    required this.canModify,
  });

  factory MobileOrderLifecycleData.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['steps'] as List? ?? [];
    final stepsList = rawSteps
        .whereType<Map<String, dynamic>>()
        .map((s) => MobileLifecycleStep.fromJson(s))
        .toList();

    return MobileOrderLifecycleData(
      orderId: (json['orderId'] as num?)?.toInt() ?? 0,
      orderNo: (json['orderNo'] ?? '').toString(),
      orderDateFormatted: (json['orderDateFormatted'] ?? '').toString(),
      companyId: (json['companyId'] as num?)?.toInt() ?? 1,
      companyName: (json['companyName'] ?? '').toString(),
      symbol: (json['symbol'] ?? '').toString(),
      side: (json['side'] ?? 'BUY').toString(),
      sideBadge: (json['sideBadge'] ?? 'Buy Order').toString(),
      orderTypeDisplay: (json['orderTypeDisplay'] ?? 'Limit').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      orderValue: (json['orderValue'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      validity: (json['validity'] ?? '').toString(),
      currentStatus: (json['currentStatus'] ?? 'OPEN').toString(),
      currentStatusTitle: (json['currentStatusTitle'] ?? 'Open').toString(),
      currentStatusDescription: (json['currentStatusDescription'] ?? '').toString(),
      estimatedCompletion: (json['estimatedCompletion'] ?? '-').toString(),
      currentStepIndex: (json['currentStepIndex'] as num?)?.toInt() ?? 1,
      totalSteps: (json['totalSteps'] as num?)?.toInt() ?? 7,
      steps: stepsList,
      escrow: json['escrow'] is Map<String, dynamic> ? MobileEscrowSummary.fromJson(json['escrow']) : null,
      counterpartyName: (json['counterpartyName'] ?? '').toString(),
      counterpartyType: (json['counterpartyType'] ?? '').toString(),
      canCancel: json['canCancel'] as bool? ?? false,
      canModify: json['canModify'] as bool? ?? false,
    );
  }
}

class MobileOrderCardData {
  final int orderId;
  final String orderNo;
  final String symbol;
  final String companyName;
  final String side;
  final String orderType;
  final int quantity;
  final double price;
  final double orderValue;
  final String status;
  final String statusBadge;
  final String statusColor;
  final String orderDateFormatted;
  final bool canCancel;
  final bool canModify;

  const MobileOrderCardData({
    required this.orderId,
    required this.orderNo,
    required this.symbol,
    required this.companyName,
    required this.side,
    required this.orderType,
    required this.quantity,
    required this.price,
    required this.orderValue,
    required this.status,
    required this.statusBadge,
    required this.statusColor,
    required this.orderDateFormatted,
    required this.canCancel,
    required this.canModify,
  });

  factory MobileOrderCardData.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) =>
        v is num ? v.toInt() : (int.tryParse(v?.toString() ?? '') ?? 0);
    double parseDouble(dynamic v) =>
        v is num ? v.toDouble() : (double.tryParse(v?.toString() ?? '') ?? 0.0);

    final qty = parseInt(json['quantity'] ?? json['qty']);
    final prc = parseDouble(json['price'] ?? json['pricePerShare']);
    final rawVal = json['orderValue'] ?? json['totalValue'] ?? json['total'];
    final orderVal = rawVal != null ? parseDouble(rawVal) : (qty * prc);
    final rawStatus = (json['status'] ?? 'PENDING').toString();
    final rawBadge = (json['statusBadge'] ?? '').toString().trim();

    String fallbackBadge(String st) {
      switch (st.trim().toUpperCase()) {
        case 'IN_ESCROW':
          return 'In Escrow';
        case 'PENDING_MATCH':
          return 'Pending Match';
        case 'PARTIALLY_FILLED':
          return 'Partially Filled';
        case 'COMPLETED':
        case 'EXECUTED':
          return 'Completed';
        case 'CANCELLED':
          return 'Cancelled';
        case 'REJECTED':
          return 'Rejected';
        case 'OPEN':
          return 'Open';
        case 'PENDING':
          return 'Pending';
        default:
          return st.isEmpty ? 'Pending' : st;
      }
    }

    return MobileOrderCardData(
      orderId: parseInt(json['orderId'] ?? json['id']),
      orderNo: (json['orderNo'] ?? json['orderNumber'] ?? '').toString(),
      symbol: (json['symbol'] ?? json['companySymbol'] ?? '').toString(),
      companyName: (json['companyName'] ?? json['company'] ?? json['name'] ?? '').toString(),
      side: (json['side'] ?? json['orderSide'] ?? json['type'] ?? 'BUY').toString(),
      orderType: (json['orderType'] ?? 'LIMIT').toString(),
      quantity: qty,
      price: prc,
      orderValue: orderVal,
      status: rawStatus,
      statusBadge: rawBadge.isNotEmpty ? rawBadge : fallbackBadge(rawStatus),
      statusColor: (json['statusColor'] ?? 'blue').toString(),
      orderDateFormatted: (json['orderDateFormatted'] ?? json['orderDate'] ?? json['placedAt'] ?? '').toString(),
      canCancel: json['canCancel'] as bool? ?? false,
      canModify: json['canModify'] as bool? ?? false,
    );
  }
}

class MobileMyOrdersData {
  final Map<String, int> tabCounts;
  final List<MobileOrderCardData> orders;
  final int totalOrders;
  final int currentPage;
  final int totalPages;

  const MobileMyOrdersData({
    required this.tabCounts,
    required this.orders,
    required this.totalOrders,
    required this.currentPage,
    required this.totalPages,
  });

  factory MobileMyOrdersData.fromJson(Map<String, dynamic> json) {
    final rawCounts = json['tabCounts'] as Map<String, dynamic>? ?? {};
    final counts = rawCounts.map((k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0));

    final rawOrders = (json['orders'] ?? json['content'] ?? json['items'] ?? json['myOrders']) as List? ?? [];
    final ordersList = rawOrders
        .whereType<Map<String, dynamic>>()
        .map((o) => MobileOrderCardData.fromJson(o))
        .toList();

    return MobileMyOrdersData(
      tabCounts: counts,
      orders: ordersList,
      totalOrders: (json['totalOrders'] as num?)?.toInt() ?? ordersList.length,
      currentPage: (json['currentPage'] as num?)?.toInt() ?? 1,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}

class MobileOrderDetailData {
  final int orderId;
  final String orderNo;
  final String symbol;
  final String companyName;
  final String side;
  final String sideBadge;
  final String orderType;
  final int quantity;
  final double price;
  final double totalValue;
  final String totalValueFormatted;
  final String placedOnFormatted;
  final String status;
  final String statusBadge;
  final String tradeId;
  final String negotiationStatus;
  final String escrowStatus;
  final String transferStatus;
  final String settlementStatus;
  final bool canCancel;
  final bool canTrackLifecycle;
  final bool canViewNegotiation;

  const MobileOrderDetailData({
    required this.orderId,
    required this.orderNo,
    required this.symbol,
    required this.companyName,
    required this.side,
    required this.sideBadge,
    required this.orderType,
    required this.quantity,
    required this.price,
    required this.totalValue,
    required this.totalValueFormatted,
    required this.placedOnFormatted,
    required this.status,
    required this.statusBadge,
    required this.tradeId,
    required this.negotiationStatus,
    required this.escrowStatus,
    required this.transferStatus,
    required this.settlementStatus,
    required this.canCancel,
    required this.canTrackLifecycle,
    required this.canViewNegotiation,
  });

  factory MobileOrderDetailData.fromJson(Map<String, dynamic> json) {
    return MobileOrderDetailData(
      orderId: (json['orderId'] as num?)?.toInt() ?? 0,
      orderNo: (json['orderNo'] ?? '').toString(),
      symbol: (json['symbol'] ?? '').toString(),
      companyName: (json['companyName'] ?? '').toString(),
      side: (json['side'] ?? 'BUY').toString(),
      sideBadge: (json['sideBadge'] ?? 'Buy Order').toString(),
      orderType: (json['orderType'] ?? 'Limit').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      totalValue: (json['totalValue'] as num?)?.toDouble() ?? 0.0,
      totalValueFormatted: (json['totalValueFormatted'] ?? '₹0.00').toString(),
      placedOnFormatted: (json['placedOnFormatted'] ?? 'Today').toString(),
      status: (json['status'] ?? 'OPEN').toString(),
      statusBadge: (json['statusBadge'] ?? 'Open').toString(),
      tradeId: (json['tradeId'] ?? '—').toString(),
      negotiationStatus: (json['negotiationStatus'] ?? 'Not Applicable').toString(),
      escrowStatus: (json['escrowStatus'] ?? 'Not Initiated').toString(),
      transferStatus: (json['transferStatus'] ?? 'Not Initiated').toString(),
      settlementStatus: (json['settlementStatus'] ?? 'Pending').toString(),
      canCancel: json['canCancel'] as bool? ?? false,
      canTrackLifecycle: json['canTrackLifecycle'] as bool? ?? true,
      canViewNegotiation: json['canViewNegotiation'] as bool? ?? false,
    );
  }
}

class MobileBuyFormData {
  final int companyId;
  final String symbol;
  final String shortCode;
  final String companyName;
  final String sector;
  final double currentPrice;
  final double priceChange;
  final double priceChangePercent;
  final bool isPositive;
  final double dayHigh;
  final double dayLow;
  final double availableCash;
  final String availableCashFormatted;
  final int defaultQuantity;
  final double defaultPrice;
  final List<int> quickQuantities;
  final String brokerageRate;
  final String gstRate;
  final String settlementCycle;

  const MobileBuyFormData({
    required this.companyId,
    required this.symbol,
    required this.shortCode,
    required this.companyName,
    required this.sector,
    required this.currentPrice,
    required this.priceChange,
    required this.priceChangePercent,
    required this.isPositive,
    required this.dayHigh,
    required this.dayLow,
    required this.availableCash,
    required this.availableCashFormatted,
    required this.defaultQuantity,
    required this.defaultPrice,
    required this.quickQuantities,
    required this.brokerageRate,
    required this.gstRate,
    required this.settlementCycle,
  });

  factory MobileBuyFormData.fromJson(Map<String, dynamic> json) {
    final rawQq = json['quickQuantities'] as List? ?? const [];
    final qq = rawQq.whereType<num>().map((e) => e.toInt()).toList();

    return MobileBuyFormData(
      companyId: (json['companyId'] as num?)?.toInt() ?? 0,
      symbol: (json['symbol'] ?? '').toString(),
      shortCode: (json['shortCode'] ?? '').toString(),
      companyName: (json['companyName'] ?? '').toString(),
      sector: (json['sector'] ?? '').toString(),
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0.0,
      priceChange: (json['priceChange'] as num?)?.toDouble() ?? 0.0,
      priceChangePercent: (json['priceChangePercent'] as num?)?.toDouble() ?? 0.0,
      isPositive: json['isPositive'] as bool? ?? true,
      dayHigh: (json['dayHigh'] as num?)?.toDouble() ?? 0.0,
      dayLow: (json['dayLow'] as num?)?.toDouble() ?? 0.0,
      availableCash: (json['availableCash'] as num?)?.toDouble() ?? 0.0,
      availableCashFormatted: (json['availableCashFormatted'] ?? '₹0.00').toString(),
      defaultQuantity: (json['defaultQuantity'] as num?)?.toInt() ?? 0,
      defaultPrice: (json['defaultPrice'] as num?)?.toDouble() ?? 0.0,
      quickQuantities: qq,
      brokerageRate: (json['brokerageRate'] ?? '').toString(),
      gstRate: (json['gstRate'] ?? '').toString(),
      settlementCycle: (json['settlementCycle'] ?? '').toString(),
    );
  }
}

class MobileSellFormData {
  final int companyId;
  final String symbol;
  final String shortCode;
  final String companyName;
  final String sector;
  final double currentPrice;
  final double priceChange;
  final double priceChangePercent;
  final bool isPositive;
  final int sharesOwned;
  final int sharesAvailable;
  final int sharesLocked;
  final double avgCostPrice;
  final double totalInvested;
  final double currentValue;
  final int defaultQuantity;
  final double defaultPrice;
  final List<int> quickQuantities;
  final String settlementCycle;

  const MobileSellFormData({
    required this.companyId,
    required this.symbol,
    required this.shortCode,
    required this.companyName,
    required this.sector,
    required this.currentPrice,
    required this.priceChange,
    required this.priceChangePercent,
    required this.isPositive,
    required this.sharesOwned,
    required this.sharesAvailable,
    required this.sharesLocked,
    required this.avgCostPrice,
    required this.totalInvested,
    required this.currentValue,
    required this.defaultQuantity,
    required this.defaultPrice,
    required this.quickQuantities,
    required this.settlementCycle,
  });

  factory MobileSellFormData.fromJson(Map<String, dynamic> json) {
    final rawQq = json['quickQuantities'] as List? ?? const [];
    final qq = rawQq.whereType<num>().map((e) => e.toInt()).toList();

    return MobileSellFormData(
      companyId: (json['companyId'] as num?)?.toInt() ?? 0,
      symbol: (json['symbol'] ?? '').toString(),
      shortCode: (json['shortCode'] ?? '').toString(),
      companyName: (json['companyName'] ?? '').toString(),
      sector: (json['sector'] ?? '').toString(),
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0.0,
      priceChange: (json['priceChange'] as num?)?.toDouble() ?? 0.0,
      priceChangePercent: (json['priceChangePercent'] as num?)?.toDouble() ?? 0.0,
      isPositive: json['isPositive'] as bool? ?? true,
      sharesOwned: (json['sharesOwned'] as num?)?.toInt() ?? 0,
      sharesAvailable: (json['sharesAvailable'] as num?)?.toInt() ?? 0,
      sharesLocked: (json['sharesLocked'] as num?)?.toInt() ?? 0,
      avgCostPrice: (json['avgCostPrice'] as num?)?.toDouble() ?? 0.0,
      totalInvested: (json['totalInvested'] as num?)?.toDouble() ?? 0.0,
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0.0,
      defaultQuantity: (json['defaultQuantity'] as num?)?.toInt() ?? 0,
      defaultPrice: (json['defaultPrice'] as num?)?.toDouble() ?? 0.0,
      quickQuantities: qq,
      settlementCycle: (json['settlementCycle'] ?? '').toString(),
    );
  }
}

class MobileOrderReviewData {
  final String symbol;
  final String companyName;
  final String side;
  final String orderType;
  final int quantity;
  final double price;
  final double orderValue;
  final double transactionFee;
  final double gst;
  final double totalCharges;
  final double totalAmount;
  final double availableBalance;
  final bool isSufficient;
  final double postOrderBalance;
  final String message;
  final String settlementType;
  final String estimatedSettlementDate;
  final String bankAccountMasked;
  final String escrowVerification;

  const MobileOrderReviewData({
    required this.symbol,
    required this.companyName,
    required this.side,
    required this.orderType,
    required this.quantity,
    required this.price,
    required this.orderValue,
    required this.transactionFee,
    required this.gst,
    required this.totalCharges,
    required this.totalAmount,
    required this.availableBalance,
    required this.isSufficient,
    required this.postOrderBalance,
    required this.message,
    required this.settlementType,
    required this.estimatedSettlementDate,
    required this.bankAccountMasked,
    required this.escrowVerification,
  });

  factory MobileOrderReviewData.fromJson(Map<String, dynamic> json) {
    return MobileOrderReviewData(
      symbol: (json['symbol'] ?? '').toString(),
      companyName: (json['companyName'] ?? '').toString(),
      side: (json['side'] ?? 'BUY').toString(),
      orderType: (json['orderType'] ?? 'LIMIT').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      orderValue: (json['orderValue'] as num?)?.toDouble() ?? 0.0,
      transactionFee: (json['transactionFee'] as num?)?.toDouble() ?? 0.0,
      gst: (json['gst'] as num?)?.toDouble() ?? 0.0,
      totalCharges: (json['totalCharges'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      availableBalance: (json['availableBalance'] as num?)?.toDouble() ?? 0.0,
      isSufficient: json['isSufficient'] as bool? ?? true,
      postOrderBalance: (json['postOrderBalance'] as num?)?.toDouble() ?? 0.0,
      message: (json['message'] ?? 'OK').toString(),
      settlementType: (json['settlementType'] ?? '').toString(),
      estimatedSettlementDate: (json['estimatedSettlementDate'] ?? '').toString(),
      bankAccountMasked: (json['bankAccountMasked'] ?? '').toString(),
      escrowVerification: (json['escrowVerification'] ?? '').toString(),
    );
  }
}
