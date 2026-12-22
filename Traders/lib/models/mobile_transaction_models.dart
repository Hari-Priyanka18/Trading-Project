class MobileTransactionModel {
  final String id;
  final int? orderId;
  final String type;
  final String company;
  final String companyName;
  final int shares;
  final double price;
  final double total;
  final String formattedTotal;
  final String date;
  final String status;
  final bool isBuy;

  const MobileTransactionModel({
    required this.id,
    this.orderId,
    required this.type,
    required this.company,
    required this.companyName,
    required this.shares,
    required this.price,
    required this.total,
    required this.formattedTotal,
    required this.date,
    required this.status,
    required this.isBuy,
  });

  factory MobileTransactionModel.fromJson(Map<String, dynamic> json) {
    final rawType = json['type']?.toString().trim().toLowerCase();
    final isBuyVal = json['isBuy'] is bool
        ? json['isBuy'] as bool
        : (rawType == null || rawType.isEmpty || rawType == 'buy');
    final t = (rawType != null && rawType.isNotEmpty)
        ? rawType
        : (isBuyVal ? 'buy' : 'sell');
    final tot = (json['total'] is num)
        ? (json['total'] as num).toDouble()
        : ((json['amount'] is num) ? (json['amount'] as num).toDouble() : 0.0);
    final rawFormattedTotal = json['formattedTotal']?.toString().trim();
    final rawFormattedAmount = json['formattedAmount']?.toString().trim();
    String resolvedFormattedTotal;
    if (rawFormattedTotal != null && rawFormattedTotal.isNotEmpty) {
      resolvedFormattedTotal = rawFormattedTotal;
    } else if (rawFormattedAmount != null &&
        rawFormattedAmount.isNotEmpty &&
        rawFormattedAmount != '-') {
      resolvedFormattedTotal = rawFormattedAmount.startsWith('₹')
          ? rawFormattedAmount
          : '₹$rawFormattedAmount';
    } else {
      resolvedFormattedTotal = '₹${tot.toStringAsFixed(0)}';
    }

    final resolvedId = (json['id'] ?? json['referenceId'] ?? json['uid'] ?? '').toString();
    final resolvedCompany = (json['company'] ?? json['symbol'] ?? '').toString();
    final resolvedCompanyName = (json['companyName'] ?? json['company'] ?? '').toString();

    return MobileTransactionModel(
      id: resolvedId,
      orderId: (json['orderId'] is num) ? (json['orderId'] as num).toInt() : null,
      type: t,
      company: resolvedCompany,
      companyName: resolvedCompanyName,
      shares: (json['shares'] is num) ? (json['shares'] as num).toInt() : 0,
      price: (json['price'] is num) ? (json['price'] as num).toDouble() : 0.0,
      total: tot,
      formattedTotal: resolvedFormattedTotal,
      date: (json['date'] ?? '-').toString(),
      status: (json['status'] ?? 'settled').toString().toLowerCase(),
      isBuy: isBuyVal,
    );
  }

  Map<String, dynamic> toLegacyMap() {
    return {
      'id': id,
      'type': type,
      'company': company,
      'shares': shares,
      'price': price,
      'total': total,
      'date': date,
      'status': status,
    };
  }
}

class MobileTransactionsPageData {
  final int totalCount;
  final List<MobileTransactionModel> transactions;

  const MobileTransactionsPageData({
    required this.totalCount,
    required this.transactions,
  });

  factory MobileTransactionsPageData.fromJson(Map<String, dynamic> json) {
    final list = <MobileTransactionModel>[];
    if (json['transactions'] is List) {
      for (final it in json['transactions']) {
        if (it is Map<String, dynamic>) {
          list.add(MobileTransactionModel.fromJson(it));
        }
      }
    }
    final rawTotalCount = json['totalCount'] ?? json['totalElements'];
    return MobileTransactionsPageData(
      totalCount: (rawTotalCount is num) ? rawTotalCount.toInt() : list.length,
      transactions: list,
    );
  }

  factory MobileTransactionsPageData.empty() {
    return const MobileTransactionsPageData(
      totalCount: 0,
      transactions: [],
    );
  }
}
