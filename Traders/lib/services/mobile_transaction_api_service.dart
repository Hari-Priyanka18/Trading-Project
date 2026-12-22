import '../core/api_config.dart';
import '../models/api_response_model.dart';
import '../models/mobile_transaction_models.dart';
import 'api_client.dart';

class MobileTransactionApiService {
  static final MobileTransactionApiService instance = MobileTransactionApiService._internal();
  final ApiClient _client = ApiClient.instance;

  MobileTransactionApiService._internal();

  /// Fetches real mobile transaction history from dedicated endpoint GET /api/v1/transactions/mobile
  /// and merges real Transfer records from GET /api/v1/portfolio/member-transactions.
  Future<ApiResponse<MobileTransactionsPageData>> getMobileTransactions({String? filter}) async {
    try {
      final normalizedFilter = filter?.trim().toLowerCase();
      final isAllFilter = normalizedFilter == null || normalizedFilter.isEmpty || normalizedFilter == 'all';
      final includeMemberTransfers = isAllFilter || normalizedFilter == 'transfer';

      String endpoint = ApiConfig.mobileTransactions;
      if (!isAllFilter) {
        endpoint += '?filter=${Uri.encodeComponent(normalizedFilter)}';
      }

      final mobileFuture = _client.get<MobileTransactionsPageData>(
        endpoint,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileTransactionsPageData.fromJson(json);
          }
          return MobileTransactionsPageData.empty();
        },
      );

      if (!includeMemberTransfers) {
        return await mobileFuture;
      }

      final transferFuture = _fetchMemberTransferTransactions();
      final results = await Future.wait<dynamic>([mobileFuture, transferFuture]);
      final mobileResp = results[0] as ApiResponse<MobileTransactionsPageData>;
      final transferResp = results[1] as ApiResponse<List<MobileTransactionModel>>;

      final mobileItems = mobileResp.isSuccess && mobileResp.data != null
          ? mobileResp.data!.transactions
          : const <MobileTransactionModel>[];
      final transferItems = transferResp.isSuccess && transferResp.data != null
          ? transferResp.data!
          : const <MobileTransactionModel>[];

      if (!mobileResp.isSuccess && !transferResp.isSuccess) {
        return mobileResp;
      }

      final merged = _mergeTransactions(
        primary: mobileItems,
        transfers: transferItems,
        sortByDate: isAllFilter && transferItems.isNotEmpty,
      );

      return ApiResponse.success(
        MobileTransactionsPageData(
          totalCount: merged.length,
          transactions: merged,
        ),
        message: mobileResp.message ?? transferResp.message,
        statusCode: mobileResp.isSuccess ? mobileResp.statusCode : transferResp.statusCode,
      );
    } catch (e) {
      return ApiResponse<MobileTransactionsPageData>.error('Failed to load transactions: $e');
    }
  }

  Future<ApiResponse<List<MobileTransactionModel>>> _fetchMemberTransferTransactions() async {
    final collected = <MobileTransactionModel>[];
    int currentPage = 1;
    int totalPages = 1;

    while (currentPage <= totalPages) {
      final resp = await _client.get<Map<String, dynamic>>(
        '${ApiConfig.memberTransactions}?period=ALL&type=Transfer&page=$currentPage&size=100',
        requiresAuth: true,
        fromJson: (json) => json is Map<String, dynamic> ? json : <String, dynamic>{},
      );

      if (!resp.isSuccess || resp.data == null) {
        if (currentPage == 1) {
          return ApiResponse.error(resp.errorMessage, statusCode: resp.statusCode);
        }
        break;
      }

      final data = resp.data!;
      final parsedPage = MobileTransactionsPageData.fromJson(data);
      for (final tx in parsedPage.transactions) {
        final t = tx.type.trim().toLowerCase();
        if (t == 'transfer' || t == 'transferred' || t.contains('transfer')) {
          collected.add(tx);
        }
      }

      totalPages = (data['totalPages'] is num) ? (data['totalPages'] as num).toInt() : 1;
      if (totalPages < 1) totalPages = 1;
      currentPage++;
      if (currentPage > 20) break;
    }

    return ApiResponse.success(collected);
  }

  List<MobileTransactionModel> _mergeTransactions({
    required List<MobileTransactionModel> primary,
    required List<MobileTransactionModel> transfers,
    required bool sortByDate,
  }) {
    final seenIds = <String>{};
    final seenKeys = <String>{};
    final merged = <MobileTransactionModel>[];

    void addIfUnique(MobileTransactionModel item) {
      final id = item.id.trim().toLowerCase();
      if (id.isNotEmpty) {
        if (!seenIds.add(id)) return;
      } else {
        final key =
            '${item.type.trim().toLowerCase()}|${item.company.trim().toLowerCase()}|${item.shares}|${item.total.toStringAsFixed(2)}|${item.date.trim().toLowerCase()}';
        if (!seenKeys.add(key)) return;
      }
      merged.add(item);
    }

    for (final item in primary) {
      addIfUnique(item);
    }
    for (final item in transfers) {
      addIfUnique(item);
    }

    if (sortByDate && merged.length > 1) {
      final indexed = merged.asMap().entries.toList();
      indexed.sort((a, b) {
        final da = _tryParseDisplayDate(a.value.date);
        final db = _tryParseDisplayDate(b.value.date);
        if (da != null && db != null) {
          final cmp = db.compareTo(da);
          if (cmp != 0) return cmp;
        } else if (da == null && db != null) {
          return 1;
        } else if (da != null && db == null) {
          return -1;
        }
        return a.key.compareTo(b.key);
      });
      return indexed.map((e) => e.value).toList();
    }

    return merged;
  }

  DateTime? _tryParseDisplayDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty || s == '-') return null;
    final iso = DateTime.tryParse(s);
    if (iso != null) return iso;
    const months = <String, int>{
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    final parts = s.replaceAll(',', ' ').split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 3) {
      final d1 = int.tryParse(parts[0]);
      final m1 = months[parts[1].toLowerCase()];
      final y1 = int.tryParse(parts[2]);
      if (d1 != null && m1 != null && y1 != null) {
        return DateTime(y1, m1, d1);
      }
      final m2 = months[parts[0].toLowerCase()];
      final d2 = int.tryParse(parts[1]);
      final y2 = int.tryParse(parts[2]);
      if (m2 != null && d2 != null && y2 != null) {
        return DateTime(y2, m2, d2);
      }
    }
    return null;
  }
}
