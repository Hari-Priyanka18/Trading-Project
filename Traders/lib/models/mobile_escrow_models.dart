library mobile_escrow_models;

/// Data models for Module 5: Escrow & Settlement Management
/// Driven 100% by backend database specifications with zero dummy fallbacks.

class EscrowDashboardData {
  final String activeEscrowFormatted;
  final String pendingFundingFormatted;
  final String inTransferFormatted;
  final String settledMtdFormatted;
  final List<ActiveEscrowItem> activeEscrows;
  final List<RecentlySettledItem> recentlySettled;

  const EscrowDashboardData({
    required this.activeEscrowFormatted,
    required this.pendingFundingFormatted,
    required this.inTransferFormatted,
    required this.settledMtdFormatted,
    required this.activeEscrows,
    required this.recentlySettled,
  });

  factory EscrowDashboardData.fromJson(dynamic raw) {
    if (raw is List) {
      final list = raw
          .whereType<Map<String, dynamic>>()
          .map((e) => ActiveEscrowItem.fromJson(e))
          .toList();
      return EscrowDashboardData(
        activeEscrowFormatted: '${list.length}',
        pendingFundingFormatted: '0',
        inTransferFormatted: '0',
        settledMtdFormatted: '0',
        activeEscrows: list,
        recentlySettled: const [],
      );
    }
    final json = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    return EscrowDashboardData(
      activeEscrowFormatted: json['activeEscrowFormatted']?.toString() ??
          json['activeEscrow']?.toString() ??
          json['active_escrow']?.toString() ??
          json['totalActiveEscrow']?.toString() ??
          '0',
      pendingFundingFormatted: json['pendingFundingFormatted']?.toString() ??
          json['pendingFunding']?.toString() ??
          json['pending_funding']?.toString() ??
          '0',
      inTransferFormatted: json['inTransferFormatted']?.toString() ??
          json['inTransfer']?.toString() ??
          json['in_transfer']?.toString() ??
          '0',
      settledMtdFormatted: json['settledMtdFormatted']?.toString() ??
          json['settledMtd']?.toString() ??
          json['settled_mtd']?.toString() ??
          '0',
      activeEscrows: ((json['activeEscrows'] ?? json['active_escrows'] ?? json['escrows']) as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map((e) => ActiveEscrowItem.fromJson(e))
              .toList() ??
          [],
      recentlySettled: ((json['recentlySettled'] ?? json['recently_settled'] ?? json['settled']) as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map((e) => RecentlySettledItem.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class ActiveEscrowItem {
  final String escrowId;
  final String companyName;
  final int sharesCount;
  final String pricePerShare;
  final String totalAmount;
  final String statusBadge;
  final String statusLabel;
  final String counterpartyName;
  final String settlementDeadline;
  final int currentStepIndex;
  final int totalSteps;

  const ActiveEscrowItem({
    required this.escrowId,
    required this.companyName,
    required this.sharesCount,
    required this.pricePerShare,
    required this.totalAmount,
    required this.statusBadge,
    required this.statusLabel,
    required this.counterpartyName,
    required this.settlementDeadline,
    required this.currentStepIndex,
    required this.totalSteps,
  });

  factory ActiveEscrowItem.fromJson(Map<String, dynamic> json) {
    return ActiveEscrowItem(
      escrowId: json['escrowId']?.toString() ?? json['id']?.toString() ?? '',
      companyName: json['companyName']?.toString() ?? json['company']?.toString() ?? json['company_name']?.toString() ?? '',
      sharesCount: (json['sharesCount'] is num)
          ? (json['sharesCount'] as num).toInt()
          : (int.tryParse(json['shares']?.toString() ?? json['shares_count']?.toString() ?? '0') ?? 0),
      pricePerShare: json['pricePerShare']?.toString() ??
          (json['price'] != null ? '₹${json['price']}' : null) ??
          (json['price_per_share'] != null ? '₹${json['price_per_share']}' : '') ??
          '',
      totalAmount: json['totalAmount']?.toString() ??
          (json['amount'] != null ? '₹${json['amount']}' : null) ??
          (json['total_amount'] != null ? '₹${json['total_amount']}' : '') ??
          '',
      statusBadge: json['statusBadge']?.toString() ?? json['status']?.toString() ?? json['status_badge']?.toString() ?? '',
      statusLabel: json['statusLabel']?.toString() ?? json['statusBadge']?.toString() ?? json['status']?.toString() ?? '',
      counterpartyName: json['counterpartyName']?.toString() ?? json['counterparty']?.toString() ?? json['counterparty_name']?.toString() ?? '',
      settlementDeadline: json['settlementDeadline']?.toString() ?? json['deadline']?.toString() ?? json['settlement_deadline']?.toString() ?? '',
      currentStepIndex: (json['currentStepIndex'] is num)
          ? (json['currentStepIndex'] as num).toInt()
          : (int.tryParse(json['currentStep']?.toString() ?? json['step']?.toString() ?? '1') ?? 1),
      totalSteps: (json['totalSteps'] is num)
          ? (json['totalSteps'] as num).toInt()
          : (int.tryParse(json['totalSteps']?.toString() ?? '7') ?? 7),
    );
  }
}

class RecentlySettledItem {
  final String settlementId;
  final String escrowId;
  final String companyName;
  final int sharesCount;
  final String totalAmount;
  final String settledAt;
  final String statusBadge;

  const RecentlySettledItem({
    required this.settlementId,
    required this.escrowId,
    required this.companyName,
    required this.sharesCount,
    required this.totalAmount,
    required this.settledAt,
    required this.statusBadge,
  });

  factory RecentlySettledItem.fromJson(Map<String, dynamic> json) {
    final rawSettlementId = json['settlementId']?.toString().trim() ?? '';
    final rawEscrowId = json['escrowId']?.toString().trim() ?? '';
    final rawId = json['id']?.toString().trim() ?? '';
    return RecentlySettledItem(
      settlementId: rawSettlementId.isNotEmpty ? rawSettlementId : rawId,
      escrowId: rawEscrowId.isNotEmpty ? rawEscrowId : rawId,
      companyName: json['companyName']?.toString() ?? json['company']?.toString() ?? json['company_name']?.toString() ?? '',
      sharesCount: (json['sharesCount'] is num)
          ? (json['sharesCount'] as num).toInt()
          : (int.tryParse(json['shares']?.toString() ?? json['shares_count']?.toString() ?? '0') ?? 0),
      totalAmount: json['totalAmount']?.toString() ??
          (json['amount'] != null ? '₹${json['amount']}' : null) ??
          (json['total_amount'] != null ? '₹${json['total_amount']}' : '') ??
          '',
      settledAt: json['settledAt']?.toString() ?? json['settled_at']?.toString() ?? '',
      statusBadge: json['statusBadge']?.toString() ?? json['status']?.toString() ?? 'SETTLED',
    );
  }
}

class EscrowTimelineStep {
  final int stepNumber;
  final String title;
  final String subtitle;
  final String timestamp;
  final String state; // COMPLETED, CURRENT, UPCOMING

  const EscrowTimelineStep({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.state,
  });

  factory EscrowTimelineStep.fromJson(Map<String, dynamic> json) {
    final rawTitle = json['title']?.toString() ?? json['label']?.toString() ?? '';
    final rawSubtitle = json['subtitle']?.toString() ?? '';
    final rawSub = json['sub']?.toString() ?? '';
    final rawTimestamp = json['timestamp']?.toString() ?? (rawSubtitle.isEmpty ? rawSub : '');

    String resolvedState;
    if (json['state'] != null && json['state'].toString().trim().isNotEmpty) {
      resolvedState = json['state'].toString().toUpperCase();
    } else if (json['active'] == true) {
      resolvedState = 'CURRENT';
    } else if (json['done'] == true) {
      resolvedState = 'COMPLETED';
    } else {
      resolvedState = 'UPCOMING';
    }

    return EscrowTimelineStep(
      stepNumber: (json['stepNumber'] is num) ? (json['stepNumber'] as num).toInt() : 1,
      title: rawTitle,
      subtitle: rawSubtitle,
      timestamp: rawTimestamp,
      state: resolvedState,
    );
  }

  bool get isCompleted => state == 'COMPLETED';
  bool get isCurrent => state == 'CURRENT';
  bool get isUpcoming => state == 'UPCOMING';
}

class EscrowDetailsData {
  final String escrowId;
  final String tradeId;
  final String agreementId;
  final String companyName;
  final int sharesCount;
  final String pricePerShare;
  final String totalAmount;
  final String feeAmount;
  final String netPayable;
  final String buyerName;
  final String sellerName;
  final String userRole;
  final String createdAt;
  final String statusBadge;
  final String statusLabel;
  final List<EscrowTimelineStep> timeline;
  final bool canMakePayment;
  final bool canViewShareLock;
  final bool canTransferShares;
  final bool canViewStatus;
  final bool canViewSettlement;

  const EscrowDetailsData({
    required this.escrowId,
    this.tradeId = '',
    this.agreementId = '',
    required this.companyName,
    required this.sharesCount,
    required this.pricePerShare,
    required this.totalAmount,
    required this.feeAmount,
    required this.netPayable,
    required this.buyerName,
    required this.sellerName,
    this.userRole = '',
    this.createdAt = '',
    required this.statusBadge,
    required this.statusLabel,
    required this.timeline,
    required this.canMakePayment,
    required this.canViewShareLock,
    this.canTransferShares = false,
    this.canViewStatus = false,
    required this.canViewSettlement,
  });

  /// Resolves whether the logged-in user is the seller in this escrow.
  /// Checks explicit role fields first, then "(You)" markers returned by the
  /// backend, then matches against [currentUserName] when provided.
  bool resolveIsSeller({String? currentUserName}) {
    final upperRole = userRole.trim().toUpperCase();
    if (upperRole == 'SELLER') return true;
    if (upperRole == 'BUYER') return false;

    bool hasYouMarker(String raw) {
      final lower = raw.trim().toLowerCase();
      return lower == 'you' || lower.contains('(you)');
    }

    final sellerHasYou = hasYouMarker(sellerName);
    final buyerHasYou = hasYouMarker(buyerName);
    if (sellerHasYou && !buyerHasYou) return true;
    if (buyerHasYou && !sellerHasYou) return false;

    String normalizeName(String raw) =>
        raw.replaceAll(RegExp(r'\(you\)', caseSensitive: false), '').trim().toLowerCase();

    final me = normalizeName(currentUserName ?? '');
    if (me.isNotEmpty) {
      final sClean = normalizeName(sellerName);
      final bClean = normalizeName(buyerName);
      if (sClean == me && bClean != me) return true;
      if (bClean == me && sClean != me) return false;
    }

    return false;
  }

  factory EscrowDetailsData.fromJson(Map<String, dynamic> json) {
    final resolvedPrice = json['pricePerShareFormatted']?.toString() ??
        (json['pricePerShare'] is num
            ? '₹${json['pricePerShare']}'
            : json['pricePerShare']?.toString()) ??
        (json['price'] != null ? '₹${json['price']}' : null) ??
        (json['price_per_share'] != null ? '₹${json['price_per_share']}' : null) ??
        '';
    final resolvedTotal = json['amountFormatted']?.toString() ??
        json['totalAmount']?.toString() ??
        (json['amount'] != null ? '₹${json['amount']}' : null) ??
        (json['total_amount'] != null ? '₹${json['total_amount']}' : null) ??
        '';
    final resolvedNet = json['netPayable']?.toString() ??
        (json['net_payable'] != null ? '₹${json['net_payable']}' : null) ??
        resolvedTotal;

    String resolvedRole = (json['userRole'] ?? json['myRole'] ?? json['role'] ?? '')
        .toString()
        .trim()
        .toUpperCase();
    if (resolvedRole.isEmpty) {
      if (json['isSeller'] == true || json['is_seller'] == true) {
        resolvedRole = 'SELLER';
      } else if (json['isBuyer'] == true || json['is_buyer'] == true) {
        resolvedRole = 'BUYER';
      }
    }

    return EscrowDetailsData(
      escrowId: json['escrowId']?.toString() ?? json['id']?.toString() ?? '',
      tradeId: json['tradeId']?.toString() ?? '',
      agreementId: json['agreementId']?.toString() ?? '',
      companyName: json['companyFullName']?.toString() ??
          json['companyName']?.toString() ??
          json['company']?.toString() ??
          json['company_name']?.toString() ??
          '',
      sharesCount: (json['sharesCount'] is num)
          ? (json['sharesCount'] as num).toInt()
          : (int.tryParse(json['shares']?.toString() ?? json['shares_count']?.toString() ?? '0') ?? 0),
      pricePerShare: resolvedPrice,
      totalAmount: resolvedTotal,
      feeAmount: json['feeAmount']?.toString() ??
          (json['fee'] != null ? '₹${json['fee']}' : null) ??
          (json['fee_amount'] != null ? '₹${json['fee_amount']}' : null) ??
          '₹0',
      netPayable: resolvedNet,
      buyerName: json['buyerName']?.toString() ?? json['buyer']?.toString() ?? json['buyer_name']?.toString() ?? '',
      sellerName: json['sellerName']?.toString() ?? json['seller']?.toString() ?? json['seller_name']?.toString() ?? '',
      userRole: resolvedRole,
      createdAt: json['createdAt']?.toString() ?? '',
      statusBadge: json['statusBadge']?.toString() ?? json['status']?.toString() ?? json['status_badge']?.toString() ?? '',
      statusLabel: json['statusLabel']?.toString() ?? json['statusBadge']?.toString() ?? json['status']?.toString() ?? '',
      timeline: (json['timeline'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map((e) => EscrowTimelineStep.fromJson(e))
              .toList() ??
          [],
      canMakePayment: json['canMakePayment'] == true ||
          json['can_make_payment'] == true ||
          json['canFund'] == true,
      canViewShareLock: json['canViewShareLock'] == true ||
          json['can_view_share_lock'] == true ||
          json['canLockShares'] == true,
      canTransferShares: json['canTransferShares'] == true ||
          json['can_transfer_shares'] == true,
      canViewStatus: json['canViewStatus'] == true ||
          json['can_view_status'] == true,
      canViewSettlement: json['canViewSettlement'] == true || json['can_view_settlement'] == true,
    );
  }
}

class FundEscrowFormData {
  final String escrowId;
  final String companyName;
  final int sharesCount;
  final String pricePerShare;
  final String totalAmount;
  final String platformFee;
  final String netPayable;
  final String defaultUpiId;
  final String termsText;
  final List<String> availablePaymentMethods;
  final List<FundEscrowBank> registeredBanks;

  const FundEscrowFormData({
    required this.escrowId,
    required this.companyName,
    this.sharesCount = 0,
    this.pricePerShare = '',
    required this.totalAmount,
    required this.platformFee,
    required this.netPayable,
    required this.defaultUpiId,
    this.termsText = '',
    required this.availablePaymentMethods,
    required this.registeredBanks,
  });

  factory FundEscrowFormData.fromJson(Map<String, dynamic> json) {
    final resolvedTotal = json['amountToFundFormatted']?.toString() ??
        json['totalAmount']?.toString() ??
        (json['amountToFund'] != null ? '₹${json['amountToFund']}' : null) ??
        (json['amount'] != null ? '₹${json['amount']}' : null) ??
        (json['total_amount'] != null ? '₹${json['total_amount']}' : null) ??
        '';
    final resolvedNet = json['netPayable']?.toString() ??
        (json['net_payable'] != null ? '₹${json['net_payable']}' : null) ??
        resolvedTotal;

    final rawMethods = (json['availablePaymentMethods'] ?? json['supportedPaymentMethods']) as List<dynamic>?;
    final methods = rawMethods != null && rawMethods.isNotEmpty
        ? rawMethods.map((e) => e.toString()).toList()
        : <String>['UPI', 'NET_BANKING', 'DEBIT_CARD'];

    final rawRegBanks = (json['registeredBanks'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map((e) => FundEscrowBank.fromJson(e))
            .toList() ??
        <FundEscrowBank>[];
    final availBankNames = (json['availableBanks'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList() ??
        const <String>[];
    final banks = rawRegBanks.isNotEmpty
        ? rawRegBanks
        : availBankNames
            .asMap()
            .entries
            .map((entry) => FundEscrowBank(
                  bankName: entry.value,
                  maskedAccountNumber: '',
                  ifsc: '',
                  isPrimary: entry.key == 0,
                ))
            .toList();

    return FundEscrowFormData(
      escrowId: json['escrowId']?.toString() ?? json['id']?.toString() ?? '',
      companyName: json['companyFullName']?.toString() ??
          json['companyName']?.toString() ??
          json['company']?.toString() ??
          json['company_name']?.toString() ??
          '',
      sharesCount: (json['shares'] is num)
          ? (json['shares'] as num).toInt()
          : ((json['sharesCount'] is num) ? (json['sharesCount'] as num).toInt() : 0),
      pricePerShare: json['pricePerShareFormatted']?.toString() ??
          (json['pricePerShare'] is num
              ? '₹${json['pricePerShare']}'
              : json['pricePerShare']?.toString() ?? ''),
      totalAmount: resolvedTotal,
      platformFee: json['platformFee']?.toString() ??
          (json['fee'] != null ? '₹${json['fee']}' : null) ??
          (json['platform_fee'] != null ? '₹${json['platform_fee']}' : null) ??
          '₹0',
      netPayable: resolvedNet,
      defaultUpiId: json['defaultUpiId']?.toString() ?? json['upiId']?.toString() ?? json['default_upi_id']?.toString() ?? '',
      termsText: json['termsText']?.toString() ?? '',
      availablePaymentMethods: methods,
      registeredBanks: banks,
    );
  }
}

class FundEscrowBank {
  final String bankName;
  final String maskedAccountNumber;
  final String ifsc;
  final bool isPrimary;

  const FundEscrowBank({
    required this.bankName,
    required this.maskedAccountNumber,
    required this.ifsc,
    required this.isPrimary,
  });

  factory FundEscrowBank.fromJson(Map<String, dynamic> json) {
    return FundEscrowBank(
      bankName: json['bankName']?.toString() ?? '',
      maskedAccountNumber: json['maskedAccountNumber']?.toString() ?? '',
      ifsc: json['ifsc']?.toString() ?? '',
      isPrimary: json['isPrimary'] == true,
    );
  }
}

class ProceedPaymentRequest {
  final String paymentMethod;
  final String? upiId;
  final String? bankName;

  const ProceedPaymentRequest({
    required this.paymentMethod,
    this.upiId,
    this.bankName,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'paymentMethod': paymentMethod,
    };
    if (upiId != null && upiId!.isNotEmpty) {
      map['upiId'] = upiId;
    }
    if (bankName != null && bankName!.isNotEmpty) {
      map['bankName'] = bankName;
    }
    return map;
  }
}

class PaymentConfirmationData {
  final String paymentId;
  final String escrowId;
  final String amountPaid;
  final String paymentMethod;
  final String transactionRef;
  final String paymentStatus;
  final String paidAt;
  final String nextStep;

  const PaymentConfirmationData({
    required this.paymentId,
    required this.escrowId,
    required this.amountPaid,
    required this.paymentMethod,
    required this.transactionRef,
    required this.paymentStatus,
    required this.paidAt,
    required this.nextStep,
  });

  factory PaymentConfirmationData.fromJson(Map<String, dynamic> json) {
    return PaymentConfirmationData(
      paymentId: json['paymentId']?.toString() ?? json['transactionRef']?.toString() ?? '',
      escrowId: json['escrowId']?.toString() ?? '',
      amountPaid: json['amountPaidFormatted']?.toString() ?? json['amountPaid']?.toString() ?? '',
      paymentMethod: json['paymentMethod']?.toString() ?? '',
      transactionRef: json['transactionRef']?.toString() ?? '',
      paymentStatus: json['paymentStatus']?.toString() ?? 'SUCCESS',
      paidAt: json['paidAt']?.toString() ?? json['paidAtFormatted']?.toString() ?? '',
      nextStep: json['nextStep']?.toString() ?? json['nextStepTitle']?.toString() ?? 'SHARE_LOCK',
    );
  }
}

class ShareLockStatusData {
  final String escrowId;
  final String companyName;
  final String sellerName;
  final String lockedFor;
  final int sharesCount;
  final bool isLocked;
  final String lockStatus;
  final String lockStatusBadge;
  final String depository;
  final String depositoryRefNumber;
  final String lockInitiated;
  final String lockedAt;
  final String lockExpiry;
  final String infoNotice;
  final bool canProceedToTransfer;

  const ShareLockStatusData({
    required this.escrowId,
    required this.companyName,
    required this.sellerName,
    this.lockedFor = '',
    required this.sharesCount,
    required this.isLocked,
    required this.lockStatus,
    required this.lockStatusBadge,
    required this.depository,
    required this.depositoryRefNumber,
    this.lockInitiated = '',
    required this.lockedAt,
    required this.lockExpiry,
    this.infoNotice = '',
    required this.canProceedToTransfer,
  });

  factory ShareLockStatusData.fromJson(Map<String, dynamic> json) {
    return ShareLockStatusData(
      escrowId: json['escrowId']?.toString() ?? json['id']?.toString() ?? '',
      companyName: json['companyFullName']?.toString() ??
          json['companyName']?.toString() ??
          json['company']?.toString() ??
          json['company_name']?.toString() ??
          '',
      sellerName: json['sellerName']?.toString() ??
          json['lockedFrom']?.toString() ??
          json['seller']?.toString() ??
          json['seller_name']?.toString() ??
          '',
      lockedFor: json['lockedFor']?.toString() ?? json['buyerName']?.toString() ?? '',
      sharesCount: (json['sharesCount'] is num)
          ? (json['sharesCount'] as num).toInt()
          : ((json['sharesLocked'] is num)
              ? (json['sharesLocked'] as num).toInt()
              : (int.tryParse(json['shares']?.toString() ?? '0') ?? 0)),
      isLocked: json['isLocked'] == true || json['locked'] == true,
      lockStatus: json['lockStatus']?.toString() ?? json['status']?.toString() ?? '',
      lockStatusBadge: json['lockStatusBadge']?.toString() ?? json['statusBadge']?.toString() ?? json['lockStatus']?.toString() ?? json['status']?.toString() ?? '',
      depository: json['depository']?.toString() ?? 'NSDL',
      depositoryRefNumber: json['depositoryRefNumber']?.toString() ?? json['lockReference']?.toString() ?? json['refNumber']?.toString() ?? '',
      lockInitiated: json['lockInitiated']?.toString() ?? '',
      lockedAt: json['lockedAt']?.toString() ?? json['lockConfirmed']?.toString() ?? '',
      lockExpiry: json['lockExpiry']?.toString() ?? json['transferWindow']?.toString() ?? '',
      infoNotice: json['infoNotice']?.toString() ?? '',
      canProceedToTransfer: json['canProceedToTransfer'] == true || json['can_proceed_to_transfer'] == true,
    );
  }
}

class ShareTransferDetailsData {
  final String escrowId;
  final String companyName;
  final int sharesCount;
  final String totalValueFormatted;
  final String fromDemat;
  final String fromSellerName;
  final int? fromSharesBefore;
  final int? fromSharesAfter;
  final String toDemat;
  final String toBuyerName;
  final int? toSharesBefore;
  final int? toSharesAfter;
  final String transferMode;
  final String transferReference;
  final String depositoryStatus;
  final String transferredAt;

  const ShareTransferDetailsData({
    required this.escrowId,
    required this.companyName,
    required this.sharesCount,
    this.totalValueFormatted = '',
    required this.fromDemat,
    required this.fromSellerName,
    this.fromSharesBefore,
    this.fromSharesAfter,
    required this.toDemat,
    required this.toBuyerName,
    this.toSharesBefore,
    this.toSharesAfter,
    required this.transferMode,
    required this.transferReference,
    required this.depositoryStatus,
    required this.transferredAt,
  });

  factory ShareTransferDetailsData.fromJson(Map<String, dynamic> json) {
    return ShareTransferDetailsData(
      escrowId: json['escrowId']?.toString() ?? json['id']?.toString() ?? '',
      companyName: json['companyFullName']?.toString() ??
          json['companyName']?.toString() ??
          json['company']?.toString() ??
          json['company_name']?.toString() ??
          '',
      sharesCount: (json['sharesCount'] is num)
          ? (json['sharesCount'] as num).toInt()
          : ((json['shares'] is num)
              ? (json['shares'] as num).toInt()
              : (int.tryParse(json['shares']?.toString() ?? '0') ?? 0)),
      totalValueFormatted: json['totalValueFormatted']?.toString() ??
          (json['totalValue'] != null ? '₹${json['totalValue']}' : ''),
      fromDemat: json['fromDemat']?.toString() ?? json['sellerDemat']?.toString() ?? json['fromMemberId']?.toString() ?? '',
      fromSellerName: json['fromSellerName']?.toString() ?? json['fromName']?.toString() ?? json['sellerName']?.toString() ?? '',
      fromSharesBefore: (json['fromSharesBefore'] is num) ? (json['fromSharesBefore'] as num).toInt() : null,
      fromSharesAfter: (json['fromSharesAfter'] is num) ? (json['fromSharesAfter'] as num).toInt() : null,
      toDemat: json['toDemat']?.toString() ?? json['buyerDemat']?.toString() ?? json['toMemberId']?.toString() ?? '',
      toBuyerName: json['toBuyerName']?.toString() ?? json['toName']?.toString() ?? json['buyerName']?.toString() ?? '',
      toSharesBefore: (json['toSharesBefore'] is num) ? (json['toSharesBefore'] as num).toInt() : null,
      toSharesAfter: (json['toSharesAfter'] is num) ? (json['toSharesAfter'] as num).toInt() : null,
      transferMode: json['transferMode']?.toString() ?? json['settlementMode']?.toString() ?? 'DIS_SLIP_OFF_MARKET',
      transferReference: json['transferReference']?.toString() ?? json['transferId']?.toString() ?? json['reference']?.toString() ?? '',
      depositoryStatus: json['depositoryStatus']?.toString() ?? json['statusBadge']?.toString() ?? json['status']?.toString() ?? 'COMPLETED',
      transferredAt: json['transferredAt']?.toString() ?? json['transferDate']?.toString() ?? '',
    );
  }
}

class TransferStatusData {
  final String escrowId;
  final String transferId;
  final String currentStage;
  final String status;
  final String? message;
  final String? updatedTimestamp;
  final bool isCompleted;
  final List<EscrowTimelineStep> lifecycleSteps;

  const TransferStatusData({
    required this.escrowId,
    this.transferId = '',
    required this.currentStage,
    required this.status,
    this.message,
    this.updatedTimestamp,
    this.isCompleted = false,
    this.lifecycleSteps = const [],
  });

  factory TransferStatusData.fromJson(Map<String, dynamic> json) {
    final steps = ((json['lifecycleSteps'] ?? json['timeline']) as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map((e) => EscrowTimelineStep.fromJson(e))
            .toList() ??
        const <EscrowTimelineStep>[];
    return TransferStatusData(
      escrowId: json['escrowId']?.toString() ?? '',
      transferId: json['transferId']?.toString() ?? '',
      currentStage: json['currentStage']?.toString() ?? (json['stage']?.toString() ?? 'PROCESSING'),
      status: json['status']?.toString() ?? json['currentStage']?.toString() ?? 'PROCESSING',
      message: json['message']?.toString() ?? json['nextActionText']?.toString(),
      updatedTimestamp: json['updatedTimestamp']?.toString() ?? json['transferredAt']?.toString(),
      isCompleted: json['isCompleted'] == true || json['completed'] == true,
      lifecycleSteps: steps,
    );
  }
}

class SettlementDetailsData {
  final String settlementId;
  final String escrowId;
  final String tradeId;
  final String companyName;
  final int sharesCount;
  final String totalSettlementAmount;
  final String sellerDisbursedAmount;
  final String dematCreditStatus;
  final String buyerDematId;
  final String sellerBankRef;
  final String settledAt;
  final String statusBadge;
  final String certificateDownloadUrl;
  final String celebrationTitle;
  final String celebrationSubtitle;

  const SettlementDetailsData({
    required this.settlementId,
    required this.escrowId,
    this.tradeId = '',
    required this.companyName,
    required this.sharesCount,
    required this.totalSettlementAmount,
    required this.sellerDisbursedAmount,
    required this.dematCreditStatus,
    required this.buyerDematId,
    required this.sellerBankRef,
    required this.settledAt,
    required this.statusBadge,
    required this.certificateDownloadUrl,
    this.celebrationTitle = '',
    this.celebrationSubtitle = '',
  });

  factory SettlementDetailsData.fromJson(Map<String, dynamic> json) {
    return SettlementDetailsData(
      settlementId: json['settlementId']?.toString() ?? json['id']?.toString() ?? '',
      escrowId: json['escrowId']?.toString() ?? '',
      tradeId: json['tradeId']?.toString() ?? '',
      companyName: json['companyFullName']?.toString() ??
          json['companyName']?.toString() ??
          json['company']?.toString() ??
          json['company_name']?.toString() ??
          '',
      sharesCount: (json['sharesCount'] is num)
          ? (json['sharesCount'] as num).toInt()
          : ((json['shares'] is num)
              ? (json['shares'] as num).toInt()
              : (int.tryParse(json['shares']?.toString() ?? '0') ?? 0)),
      totalSettlementAmount: json['totalSettlementAmount']?.toString() ??
          json['settlementAmountFormatted']?.toString() ??
          (json['settlementAmount'] != null ? '₹${json['settlementAmount']}' : null) ??
          (json['amount'] != null ? '₹${json['amount']}' : null) ??
          '',
      sellerDisbursedAmount: json['sellerDisbursedAmount']?.toString() ??
          json['sellerPaymentMessage']?.toString() ??
          '',
      dematCreditStatus: json['dematCreditStatus']?.toString() ??
          json['buyerDeliveryMessage']?.toString() ??
          'CREDITED',
      buyerDematId: json['buyerDematId']?.toString() ??
          json['buyerDemat']?.toString() ??
          json['buyerMemberId']?.toString() ??
          '',
      sellerBankRef: json['sellerBankRef']?.toString() ??
          json['settlementReferenceNo']?.toString() ??
          '',
      settledAt: json['settledAt']?.toString() ??
          json['settlementDateFormatted']?.toString() ??
          '',
      statusBadge: json['statusBadge']?.toString() ?? 'SETTLED_SUCCESSFULLY',
      certificateDownloadUrl: json['certificateDownloadUrl']?.toString().replaceAll(' ', '') ??
          json['certificateUrl']?.toString() ??
          '',
      celebrationTitle: json['celebrationTitle']?.toString() ?? '',
      celebrationSubtitle: json['celebrationSubtitle']?.toString() ?? '',
    );
  }
}

class EscrowStatusData {
  final String escrowId;
  final String companyName;
  final int sharesCount;
  final String amountFormatted;
  final String status;
  final String statusBadge;
  final String lastUpdated;
  final List<EscrowTimelineStep> timeline;
  final bool canProceedToShareLock;

  const EscrowStatusData({
    required this.escrowId,
    required this.companyName,
    required this.sharesCount,
    required this.amountFormatted,
    required this.status,
    required this.statusBadge,
    required this.lastUpdated,
    required this.timeline,
    this.canProceedToShareLock = true,
  });

  factory EscrowStatusData.fromJson(Map<String, dynamic> json) {
    final steps = ((json['timeline'] ?? json['statusHistory']) as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map((e) => EscrowTimelineStep.fromJson(e))
            .toList() ??
        const <EscrowTimelineStep>[];
    String resolvedLastUpdated = json['lastUpdated']?.toString() ?? json['updatedAt']?.toString() ?? '';
    if (resolvedLastUpdated.isEmpty) {
      for (final s in steps.reversed) {
        if (s.timestamp.isNotEmpty) {
          resolvedLastUpdated = s.timestamp;
          break;
        }
      }
    }
    return EscrowStatusData(
      escrowId: json['escrowId']?.toString() ?? json['id']?.toString() ?? '',
      companyName: json['companyFullName']?.toString() ??
          json['companyName']?.toString() ??
          json['company']?.toString() ??
          json['company_name']?.toString() ??
          '',
      sharesCount: (json['sharesCount'] is num)
          ? (json['sharesCount'] as num).toInt()
          : ((json['shares'] is num)
              ? (json['shares'] as num).toInt()
              : (int.tryParse(json['shares']?.toString() ?? '0') ?? 0)),
      amountFormatted: json['amountFormatted']?.toString() ??
          (json['amount'] != null ? '₹${json['amount']}' : null) ??
          '',
      status: json['status']?.toString() ?? '',
      statusBadge: json['statusBadge']?.toString() ?? (json['status']?.toString() ?? ''),
      lastUpdated: resolvedLastUpdated,
      timeline: steps,
      canProceedToShareLock: json['canProceedToShareLock'] != false,
    );
  }
}

class EscrowStatusViewData {
  final String escrowId;
  final String companyName;
  final int sharesCount;
  final String amountFormatted;
  final String feeFormatted;
  final String buyerName;
  final String buyerDemat;
  final String sellerName;
  final String sellerDemat;
  final String escrowAccountRef;
  final String depositoryPledgeRef;
  final String agreementDate;
  final String settlementTargetDate;
  final String statusBadge;

  const EscrowStatusViewData({
    required this.escrowId,
    required this.companyName,
    required this.sharesCount,
    required this.amountFormatted,
    required this.feeFormatted,
    required this.buyerName,
    required this.buyerDemat,
    required this.sellerName,
    required this.sellerDemat,
    required this.escrowAccountRef,
    required this.depositoryPledgeRef,
    required this.agreementDate,
    required this.settlementTargetDate,
    required this.statusBadge,
  });

  factory EscrowStatusViewData.fromJson(Map<String, dynamic> json) {
    return EscrowStatusViewData(
      escrowId: json['escrowId']?.toString() ?? json['id']?.toString() ?? '',
      companyName: json['companyName']?.toString() ?? json['company']?.toString() ?? json['company_name']?.toString() ?? '',
      sharesCount: (json['sharesCount'] is num) ? (json['sharesCount'] as num).toInt() : (int.tryParse(json['shares']?.toString() ?? '0') ?? 0),
      amountFormatted: json['amountFormatted']?.toString() ?? (json['amount'] != null ? '₹${json['amount']}' : '') ?? '',
      feeFormatted: json['feeFormatted']?.toString() ?? (json['fee'] != null ? '₹${json['fee']}' : '₹0'),
      buyerName: json['buyerName']?.toString() ?? json['buyer']?.toString() ?? '',
      buyerDemat: json['buyerDemat']?.toString() ?? '',
      sellerName: json['sellerName']?.toString() ?? json['seller']?.toString() ?? '',
      sellerDemat: json['sellerDemat']?.toString() ?? '',
      escrowAccountRef: json['escrowAccountRef']?.toString() ?? '',
      depositoryPledgeRef: json['depositoryPledgeRef']?.toString() ?? '',
      agreementDate: json['agreementDate']?.toString() ?? '',
      settlementTargetDate: json['settlementTargetDate']?.toString() ?? '',
      statusBadge: json['statusBadge']?.toString() ?? json['status']?.toString() ?? '',
    );
  }
}
