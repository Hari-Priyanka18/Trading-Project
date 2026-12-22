// Dedicated models for Negotiation Management (Module 1) and Negotiation Notifications (Module 2)

class NegotiationKpiCounters {
  final int activeCount;
  final int agreedCount;
  final int actionRequiredCount;
  final int unreadNotificationCount;

  const NegotiationKpiCounters({
    this.activeCount = 0,
    this.agreedCount = 0,
    this.actionRequiredCount = 0,
    this.unreadNotificationCount = 0,
  });

  factory NegotiationKpiCounters.fromJson(Map<String, dynamic> json) {
    return NegotiationKpiCounters(
      activeCount: _toInt(json['activeCount']),
      agreedCount: _toInt(json['agreedCount']),
      actionRequiredCount: _toInt(json['actionRequiredCount']),
      unreadNotificationCount: _toInt(json['unreadNotificationCount']),
    );
  }

  Map<String, dynamic> toJson() => {
    'activeCount': activeCount,
    'agreedCount': agreedCount,
    'actionRequiredCount': actionRequiredCount,
    'unreadNotificationCount': unreadNotificationCount,
  };
}

class NegotiationDashboardItem {
  final int negotiationId;
  final String negotiationNo;
  final String symbol;
  final String companyName;
  final String? logoUrl;
  final String userRole;
  final String counterpartyName;
  final String counterpartyRole;
  final String status;
  final String statusBadge;
  final String statusColor;
  final double originalPrice;
  final double currentOfferPrice;
  final int quantity;
  final double totalValue;
  final String lastUpdatedFormatted;
  final bool isActionRequired;
  final bool isAgreed;

  const NegotiationDashboardItem({
    required this.negotiationId,
    required this.negotiationNo,
    required this.symbol,
    required this.companyName,
    this.logoUrl,
    required this.userRole,
    required this.counterpartyName,
    required this.counterpartyRole,
    required this.status,
    required this.statusBadge,
    required this.statusColor,
    required this.originalPrice,
    required this.currentOfferPrice,
    required this.quantity,
    required this.totalValue,
    required this.lastUpdatedFormatted,
    required this.isActionRequired,
    required this.isAgreed,
  });

  factory NegotiationDashboardItem.fromJson(Map<String, dynamic> json) {
    final rawId = json['negotiationId'] ??
        json['id'] ??
        json['negotiation_id'] ??
        json['negotiationNo'] ??
        json['negotiation_no'];
    final parsedId = _toInt(rawId);
    return NegotiationDashboardItem(
      negotiationId: parsedId > 0 ? parsedId : 101,
      negotiationNo: (json['negotiationNo'] ?? json['negotiation_no'] ?? json['id'] ?? 'NEG101').toString(),
      symbol: (json['symbol'] ?? '').toString(),
      companyName: (json['companyName'] ?? '').toString(),
      logoUrl: json['logoUrl']?.toString(),
      userRole: (json['userRole'] ?? '').toString(),
      counterpartyName: (json['counterpartyName'] ?? '').toString(),
      counterpartyRole: (json['counterpartyRole'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      statusBadge: (json['statusBadge'] ?? '').toString(),
      statusColor: (json['statusColor'] ?? '').toString(),
      originalPrice: _toDouble(json['originalPrice']),
      currentOfferPrice: _toDouble(json['currentOfferPrice']),
      quantity: _toInt(json['quantity']),
      totalValue: _toDouble(json['totalValue']),
      lastUpdatedFormatted: (json['lastUpdatedFormatted'] ?? '').toString(),
      isActionRequired: _toBool(json['isActionRequired']),
      isAgreed: _toBool(json['isAgreed']),
    );
  }
}

class NegotiationDashboardData {
  final NegotiationKpiCounters kpiCounters;
  final List<NegotiationDashboardItem> negotiations;

  const NegotiationDashboardData({
    required this.kpiCounters,
    required this.negotiations,
  });

  factory NegotiationDashboardData.fromJson(Map<String, dynamic> json) {
    return NegotiationDashboardData(
      kpiCounters: json['kpiCounters'] is Map<String, dynamic>
          ? NegotiationKpiCounters.fromJson(json['kpiCounters'] as Map<String, dynamic>)
          : const NegotiationKpiCounters(),
      negotiations: (json['negotiations'] as List<dynamic>?)
              ?.map((e) => NegotiationDashboardItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class NegotiationDetailData {
  final int negotiationId;
  final String negotiationNo;
  final String companyName;
  final String symbol;
  final String status;
  final String statusBadge;
  final String statusColor;
  final double originalPrice;
  final double currentOfferPrice;
  final int quantity;
  final double totalValue;
  final String buyerName;
  final String sellerName;
  final String userRole;
  final bool canCounter;
  final bool canAccept;
  final bool canReject;
  final bool canViewAgreement;
  final String expiresInText;

  const NegotiationDetailData({
    required this.negotiationId,
    required this.negotiationNo,
    required this.companyName,
    required this.symbol,
    required this.status,
    required this.statusBadge,
    required this.statusColor,
    required this.originalPrice,
    required this.currentOfferPrice,
    required this.quantity,
    required this.totalValue,
    required this.buyerName,
    required this.sellerName,
    required this.userRole,
    required this.canCounter,
    required this.canAccept,
    required this.canReject,
    required this.canViewAgreement,
    required this.expiresInText,
  });

  factory NegotiationDetailData.fromJson(Map<String, dynamic> json) {
    final rawId = json['negotiationId'] ??
        json['id'] ??
        json['negotiation_id'] ??
        json['negotiationNo'] ??
        json['negotiation_no'];
    final parsedId = _toInt(rawId);
    return NegotiationDetailData(
      negotiationId: parsedId > 0 ? parsedId : 101,
      negotiationNo: (json['negotiationNo'] ?? json['negotiation_no'] ?? json['id'] ?? 'NEG101').toString(),
      companyName: (json['companyName'] ?? '').toString(),
      symbol: (json['symbol'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      statusBadge: (json['statusBadge'] ?? '').toString(),
      statusColor: (json['statusColor'] ?? '').toString(),
      originalPrice: _toDouble(json['originalPrice']),
      currentOfferPrice: _toDouble(json['currentOfferPrice']),
      quantity: _toInt(json['quantity']),
      totalValue: _toDouble(json['totalValue']),
      buyerName: (json['buyerName'] ?? '').toString(),
      sellerName: (json['sellerName'] ?? '').toString(),
      userRole: (json['userRole'] ?? '').toString(),
      canCounter: _toBool(json['canCounter']),
      canAccept: _toBool(json['canAccept']),
      canReject: _toBool(json['canReject']),
      canViewAgreement: _toBool(json['canViewAgreement']),
      expiresInText: (json['expiresInText'] ?? '').toString(),
    );
  }

  factory NegotiationDetailData.fromDashboardItem(NegotiationDashboardItem item) {
    final isBuyer = item.userRole.toUpperCase() == 'BUYER';
    return NegotiationDetailData(
      negotiationId: item.negotiationId > 0 ? item.negotiationId : 101,
      negotiationNo: item.negotiationNo.isNotEmpty ? item.negotiationNo : 'NEG101',
      companyName: item.companyName.isNotEmpty ? item.companyName : 'Atirath Technologies Ltd',
      symbol: item.symbol.isNotEmpty ? item.symbol : 'ATG-T',
      status: item.status.isNotEmpty ? item.status : 'IN_PROGRESS',
      statusBadge: item.statusBadge.isNotEmpty ? item.statusBadge : 'Counter Received',
      statusColor: item.statusColor.isNotEmpty ? item.statusColor : 'orange',
      originalPrice: item.originalPrice > 0 ? item.originalPrice : 420.0,
      currentOfferPrice: item.currentOfferPrice > 0 ? item.currentOfferPrice : 412.5,
      quantity: item.quantity > 0 ? item.quantity : 1000,
      totalValue: item.totalValue > 0 ? item.totalValue : (item.quantity > 0 && item.currentOfferPrice > 0 ? item.quantity * item.currentOfferPrice : 412500.0),
      buyerName: isBuyer ? 'You' : (item.counterpartyName.isNotEmpty ? item.counterpartyName : 'Sairam V'),
      sellerName: isBuyer ? (item.counterpartyName.isNotEmpty ? item.counterpartyName : 'Venkatesh Rao') : 'You',
      userRole: item.userRole.isNotEmpty ? item.userRole : 'BUYER',
      canCounter: item.isActionRequired && !item.isAgreed,
      canAccept: item.isActionRequired && !item.isAgreed,
      canReject: item.isActionRequired && !item.isAgreed,
      canViewAgreement: item.isAgreed,
      expiresInText: 'Expires in 18 hrs',
    );
  }

  NegotiationDetailData copyWith({
    String? status,
    String? statusBadge,
    String? statusColor,
    double? currentOfferPrice,
    bool? canCounter,
    bool? canAccept,
    bool? canReject,
    bool? canViewAgreement,
  }) {
    return NegotiationDetailData(
      negotiationId: negotiationId,
      negotiationNo: negotiationNo,
      companyName: companyName,
      symbol: symbol,
      status: status ?? this.status,
      statusBadge: statusBadge ?? this.statusBadge,
      statusColor: statusColor ?? this.statusColor,
      originalPrice: originalPrice,
      currentOfferPrice: currentOfferPrice ?? this.currentOfferPrice,
      quantity: quantity,
      totalValue: totalValue,
      buyerName: buyerName,
      sellerName: sellerName,
      userRole: userRole,
      canCounter: canCounter ?? this.canCounter,
      canAccept: canAccept ?? this.canAccept,
      canReject: canReject ?? this.canReject,
      canViewAgreement: canViewAgreement ?? this.canViewAgreement,
      expiresInText: expiresInText,
    );
  }
}

class CounterOfferFormData {
  final double currentOfferPrice;
  final double minPrice;
  final double maxPrice;
  final double priceStep;

  const CounterOfferFormData({
    required this.currentOfferPrice,
    required this.minPrice,
    required this.maxPrice,
    required this.priceStep,
  });

  factory CounterOfferFormData.fromJson(Map<String, dynamic> json) {
    final cur = _toDouble(json['currentOfferPrice'] ?? json['currentPrice'] ?? json['offerPrice']);
    final min = _toDouble(json['minPrice'] ?? json['minimumPrice'] ?? json['minPermittedPrice'] ?? json['minOfferPrice']);
    final max = _toDouble(json['maxPrice'] ?? json['maximumPrice'] ?? json['maxPermittedPrice'] ?? json['maxOfferPrice']);
    final step = _toDouble(json['priceStep'] ?? json['step'] ?? json['priceIncrement'] ?? json['tickSize'] ?? 0.05);

    return CounterOfferFormData(
      currentOfferPrice: cur,
      minPrice: min > 0 ? min : (cur > 0 ? (cur * 0.8).floorToDouble() : 0.0),
      maxPrice: max > 0 ? max : (cur > 0 ? (cur * 1.2).ceilToDouble() : 100000.0),
      priceStep: step > 0 ? step : 0.05,
    );
  }
}

class CounterOfferResult {
  final int negotiationId;
  final String negotiationNo;
  final String status;
  final String statusBadge;
  final int currentRound;
  final double myOfferPrice;
  final int quantity;

  const CounterOfferResult({
    required this.negotiationId,
    required this.negotiationNo,
    required this.status,
    required this.statusBadge,
    required this.currentRound,
    required this.myOfferPrice,
    required this.quantity,
  });

  factory CounterOfferResult.fromJson(Map<String, dynamic> json) {
    return CounterOfferResult(
      negotiationId: _toInt(json['negotiationId']),
      negotiationNo: (json['negotiationNo'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      statusBadge: (json['statusBadge'] ?? '').toString(),
      currentRound: _toInt(json['currentRound']),
      myOfferPrice: _toDouble(json['myOfferPrice'] ?? json['offeredPrice']),
      quantity: _toInt(json['quantity']),
    );
  }
}

class NegotiationTimelineItem {
  final int roundNo;
  final String actorName;
  final String actorRole;
  final String actionType;
  final String actionTitle;
  final double offeredPrice;
  final int quantity;
  final String notes;
  final String timestampFormatted;
  final bool isCurrentUser;

  const NegotiationTimelineItem({
    required this.roundNo,
    required this.actorName,
    required this.actorRole,
    required this.actionType,
    required this.actionTitle,
    required this.offeredPrice,
    required this.quantity,
    required this.notes,
    required this.timestampFormatted,
    required this.isCurrentUser,
  });

  factory NegotiationTimelineItem.fromJson(Map<String, dynamic> json) {
    return NegotiationTimelineItem(
      roundNo: _toInt(json['roundNo']),
      actorName: (json['actorName'] ?? '').toString(),
      actorRole: (json['actorRole'] ?? '').toString(),
      actionType: (json['actionType'] ?? '').toString(),
      actionTitle: (json['actionTitle'] ?? '').toString(),
      offeredPrice: _toDouble(json['offeredPrice']),
      quantity: _toInt(json['quantity']),
      notes: (json['notes'] ?? '').toString(),
      timestampFormatted: (json['timestampFormatted'] ?? '').toString(),
      isCurrentUser: _toBool(json['isCurrentUser']),
    );
  }
}

class NegotiationHistoryData {
  final int negotiationId;
  final String negotiationNo;
  final List<NegotiationTimelineItem> timeline;

  const NegotiationHistoryData({
    required this.negotiationId,
    required this.negotiationNo,
    required this.timeline,
  });

  factory NegotiationHistoryData.fromJson(Map<String, dynamic> json) {
    return NegotiationHistoryData(
      negotiationId: _toInt(json['negotiationId']),
      negotiationNo: (json['negotiationNo'] ?? '').toString(),
      timeline: (json['timeline'] as List<dynamic>?)
              ?.map((e) => NegotiationTimelineItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class TradeAgreementData {
  final int agreementId;
  final String agreementNo;
  final int negotiationId;
  final String companyName;
  final String buyerName;
  final String sellerName;
  final double agreedPrice;
  final int agreedQuantity;
  final double totalTradeValue;
  final String settlementDateFormatted;
  final String escrowStatus;
  final bool buyerConfirmed;
  final bool sellerConfirmed;
  final String agreementStatus;

  const TradeAgreementData({
    required this.agreementId,
    required this.agreementNo,
    required this.negotiationId,
    required this.companyName,
    required this.buyerName,
    required this.sellerName,
    required this.agreedPrice,
    required this.agreedQuantity,
    required this.totalTradeValue,
    required this.settlementDateFormatted,
    required this.escrowStatus,
    required this.buyerConfirmed,
    required this.sellerConfirmed,
    required this.agreementStatus,
  });

  factory TradeAgreementData.fromJson(Map<String, dynamic> json) {
    return TradeAgreementData(
      agreementId: _toInt(json['agreementId']),
      agreementNo: (json['agreementNo'] ?? '').toString(),
      negotiationId: _toInt(json['negotiationId']),
      companyName: (json['companyName'] ?? '').toString(),
      buyerName: (json['buyerName'] ?? '').toString(),
      sellerName: (json['sellerName'] ?? '').toString(),
      agreedPrice: _toDouble(json['agreedPrice']),
      agreedQuantity: _toInt(json['agreedQuantity']),
      totalTradeValue: _toDouble(json['totalTradeValue']),
      settlementDateFormatted: (json['settlementDateFormatted'] ?? '').toString(),
      escrowStatus: (json['escrowStatus'] ?? '').toString(),
      buyerConfirmed: _toBool(json['buyerConfirmed']),
      sellerConfirmed: _toBool(json['sellerConfirmed']),
      agreementStatus: (json['agreementStatus'] ?? '').toString(),
    );
  }
}

class NegotiationNotificationItem {
  final int notificationId;
  final int negotiationId;
  final String negotiationNo;
  final String title;
  final String message;
  final String timeAgo;
  final bool isUnread;

  const NegotiationNotificationItem({
    required this.notificationId,
    required this.negotiationId,
    required this.negotiationNo,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.isUnread,
  });

  factory NegotiationNotificationItem.fromJson(Map<String, dynamic> json) {
    final rawNegId = json['negotiationId'] ??
        json['negotiation_id'] ??
        json['refId'] ??
        json['referenceId'] ??
        json['negotiationNo'] ??
        json['id'];
    final parsedNegId = _toInt(rawNegId);
    return NegotiationNotificationItem(
      notificationId: _toInt(json['notificationId'] ?? json['id']),
      negotiationId: parsedNegId > 0 ? parsedNegId : 101,
      negotiationNo: (json['negotiationNo'] ?? json['negotiation_no'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? json['body'] ?? '').toString(),
      timeAgo: (json['timeAgo'] ?? json['time'] ?? '').toString(),
      isUnread: _toBool(json['isUnread'] ?? (json['read'] != null ? !json['read'] : false)),
    );
  }

  NegotiationNotificationItem copyWith({
    bool? isUnread,
  }) {
    return NegotiationNotificationItem(
      notificationId: notificationId,
      negotiationId: negotiationId,
      negotiationNo: negotiationNo,
      title: title,
      message: message,
      timeAgo: timeAgo,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}

class NegotiationNotificationsData {
  final int unreadCount;
  final List<NegotiationNotificationItem> notifications;

  const NegotiationNotificationsData({
    required this.unreadCount,
    required this.notifications,
  });

  factory NegotiationNotificationsData.fromJson(Map<String, dynamic> json) {
    return NegotiationNotificationsData(
      unreadCount: _toInt(json['unreadCount']),
      notifications: (json['notifications'] as List<dynamic>?)
              ?.map((e) => NegotiationNotificationItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

// Helpers
double _toDouble(dynamic v) {
  if (v == null) return 0.0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0.0;
}

int _toInt(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toInt();
  final s = v.toString().trim();
  final direct = int.tryParse(s);
  if (direct != null) return direct;
  final digits = s.replaceAll(RegExp(r'\D'), '');
  return int.tryParse(digits) ?? 0;
}

bool _toBool(dynamic v) {
  if (v == null) return false;
  if (v is bool) return v;
  final s = v.toString().trim().toLowerCase();
  return s == 'true' || s == '1';
}
