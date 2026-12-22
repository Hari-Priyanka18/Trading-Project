import '../core/api_config.dart';
import '../models/api_response_model.dart';
import '../models/stock_model.dart';
import 'api_client.dart';

class MobileMarketApiService {
  static final MobileMarketApiService instance = MobileMarketApiService._internal();
  final ApiClient _client = ApiClient.instance;

  MobileMarketApiService._internal();

  /// Fetches real mobile market overview data from GET /api/v1/market/mobile/overview
  Future<ApiResponse<MobileMarketOverviewData>> getMarketOverview() async {
    try {
      final response = await _client.get<MobileMarketOverviewData>(
        ApiConfig.mobileMarketOverview,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileMarketOverviewData.fromJson(json);
          }
          return MobileMarketOverviewData.empty();
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<MobileMarketOverviewData>.error('Failed to load market overview: $e');
    }
  }

  /// Fetches real mobile companies list with optional sector, search keyword, and filter
  Future<ApiResponse<List<Stock>>> getCompanies({
    String? sector,
    String? search,
    String? filter,
  }) async {
    try {
      final query = <String>[];
      if (sector != null && sector.isNotEmpty && sector.toLowerCase() != 'all') {
        query.add('sector=${Uri.encodeComponent(sector)}');
      }
      if (search != null && search.trim().isNotEmpty) {
        query.add('search=${Uri.encodeComponent(search.trim())}');
      }
      if (filter != null && filter.isNotEmpty && filter.toLowerCase() != 'all') {
        query.add('filter=${Uri.encodeComponent(filter)}');
      }

      final endpoint = query.isEmpty
          ? ApiConfig.mobileMarketCompanies
          : '${ApiConfig.mobileMarketCompanies}?${query.join('&')}';

      final response = await _client.get<List<Stock>>(
        endpoint,
        requiresAuth: true,
        fromJson: (json) {
          if (json is List) {
            return json
                .whereType<Map<String, dynamic>>()
                .map((item) => Stock.fromDto(item))
                .toList();
          }
          return <Stock>[];
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<List<Stock>>.error('Failed to load companies: $e');
    }
  }

  /// Fetches full mobile stock details by symbol or company ID from GET /api/v1/market/mobile/companies/{identifier}
  Future<ApiResponse<Stock>> getCompanyDetails(String identifier) async {
    try {
      final response = await _client.get<Stock>(
        ApiConfig.mobileMarketCompanyDetails(identifier),
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return Stock.fromDto(json);
          }
          return Stock.fromDto(const {});
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<Stock>.error('Failed to load company details: $e');
    }
  }

  /// Fetches OHLC price candles for mobile chart screen
  Future<ApiResponse<List<PriceCandle>>> getPriceHistory(
    String identifier, {
    String interval = 'DAY',
  }) async {
    try {
      final response = await _client.get<List<PriceCandle>>(
        ApiConfig.mobileMarketPriceHistory(identifier, interval: interval),
        requiresAuth: true,
        fromJson: (json) {
          if (json is List) {
            return json
                .whereType<Map<String, dynamic>>()
                .map((item) => PriceCandle.fromJson(item))
                .toList();
          }
          return <PriceCandle>[];
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<List<PriceCandle>>.error('Failed to load price history: $e');
    }
  }

  /// Fetches recent trades from GET /api/v1/market/mobile/trades/recent
  Future<ApiResponse<List<RecentTradeItem>>> getRecentTrades({
    int? companyId,
    int limit = 20,
  }) async {
    try {
      final response = await _client.get<List<RecentTradeItem>>(
        ApiConfig.mobileMarketRecentTrades(companyId: companyId, limit: limit),
        requiresAuth: true,
        fromJson: (json) {
          if (json is List) {
            return json.whereType<Map<String, dynamic>>().map((t) {
              final price = (t['tradePrice'] as num?)?.toDouble() ?? 0.0;
              final qty = (t['quantity'] as num?)?.toInt() ?? 0;
              final isBuy = t['orderSide'] != null
                  ? t['orderSide'].toString().toUpperCase() == 'BUY'
                  : true;
              final timeStr = (t['tradeTime'] ?? t['executedAt'] ?? '').toString();
              String time = timeStr;
              final parsed = DateTime.tryParse(timeStr);
              if (parsed != null) {
                final h = parsed.hour.toString().padLeft(2, '0');
                final m = parsed.minute.toString().padLeft(2, '0');
                final s = parsed.second.toString().padLeft(2, '0');
                time = '$h:$m:$s';
              }
              return RecentTradeItem(
                time: time.isNotEmpty ? time : '12:00:00',
                isBuy: isBuy,
                price: price,
                quantity: qty,
              );
            }).toList();
          }
          return <RecentTradeItem>[];
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<List<RecentTradeItem>>.error('Failed to load recent trades: $e');
    }
  }

  /// Fetches all documents from GET /api/v1/market/mobile/documents
  Future<ApiResponse<List<CompanyDocumentItem>>> getAllDocuments({
    String? category,
    String? search,
  }) async {
    try {
      final response = await _client.get<List<CompanyDocumentItem>>(
        ApiConfig.mobileMarketDocuments(category: category, search: search),
        requiresAuth: true,
        fromJson: (json) {
          if (json is List) {
            return json
                .whereType<Map<String, dynamic>>()
                .map((d) => CompanyDocumentItem.fromJson(d))
                .toList();
          }
          return <CompanyDocumentItem>[];
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<List<CompanyDocumentItem>>.error('Failed to load documents: $e');
    }
  }

  /// Fetches documents for a specific company
  Future<ApiResponse<List<CompanyDocumentItem>>> getCompanyDocuments(
    String identifier, {
    String? category,
  }) async {
    try {
      final response = await _client.get<List<CompanyDocumentItem>>(
        ApiConfig.mobileMarketCompanyDocuments(identifier, category: category),
        requiresAuth: true,
        fromJson: (json) {
          if (json is List) {
            return json
                .whereType<Map<String, dynamic>>()
                .map((d) => CompanyDocumentItem.fromJson(d))
                .toList();
          }
          return <CompanyDocumentItem>[];
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<List<CompanyDocumentItem>>.error('Failed to load company documents: $e');
    }
  }

  /// Fetches active sectors from GET /api/v1/market/mobile/sectors
  Future<ApiResponse<List<String>>> getSectors() async {
    try {
      final response = await _client.get<List<String>>(
        ApiConfig.mobileMarketSectors,
        requiresAuth: true,
        fromJson: (json) {
          if (json is List) {
            return json.map((e) => e.toString()).toList();
          }
          return <String>[];
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<List<String>>.error('Failed to load sectors: $e');
    }
  }
}
