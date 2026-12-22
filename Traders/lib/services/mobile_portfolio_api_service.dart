import '../core/api_config.dart';
import '../models/api_response_model.dart';
import '../models/mobile_pnl_models.dart';
import '../models/mobile_portfolio_models.dart';
import '../models/mobile_trade_history_models.dart';
import 'api_client.dart';

class MobilePortfolioApiService {
  static final MobilePortfolioApiService instance = MobilePortfolioApiService._internal();
  final ApiClient _client = ApiClient.instance;

  MobilePortfolioApiService._internal();

  bool _shouldFallback(ApiResponse resp) {
    if (resp.statusCode == 404 || resp.statusCode == 405) return true;
    if (resp.statusCode == 500 && (resp.message?.contains('No static resource') ?? false)) {
      return true;
    }
    return false;
  }

  Future<ApiResponse<T>> _getWithFallback<T>(
    List<String> paths, {
    Map<String, dynamic>? queryParams,
    T Function(dynamic)? fromJson,
  }) async {
    ApiResponse<T>? lastResp;
    for (final path in paths) {
      final resp = await _client.get<T>(
        path,
        queryParams: queryParams,
        requiresAuth: true,
        fromJson: fromJson,
      );
      if (resp.success && resp.data != null) {
        return resp;
      }
      lastResp = resp;
      if (!_shouldFallback(resp)) {
        return resp;
      }
    }
    return lastResp ?? ApiResponse<T>.error('Trade history endpoint unavailable');
  }

  Map<String, String> _buildTradeHistoryQueryParams({
    int? page,
    int? size,
    String? search,
    String? company,
    String? tradeType,
    String? status,
    String? startDate,
    String? endDate,
  }) {
    final params = <String, String>{};
    if (page != null) params['page'] = page.toString();
    if (size != null) params['size'] = size.toString();
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (company != null && company.trim().isNotEmpty && company.trim().toLowerCase() != 'all') {
      params['company'] = company.trim();
    }
    if (tradeType != null && tradeType.trim().isNotEmpty && tradeType.trim().toLowerCase() != 'all') {
      params['tradeType'] = tradeType.trim().toUpperCase();
    }
    if (status != null && status.trim().isNotEmpty && status.trim().toLowerCase() != 'all') {
      params['status'] = status.trim().toUpperCase();
    }
    if (startDate != null && startDate.trim().isNotEmpty) {
      params['startDate'] = startDate.trim();
    }
    if (endDate != null && endDate.trim().isNotEmpty) {
      params['endDate'] = endDate.trim();
    }
    return params;
  }

  /// Fetches real mobile portfolio data from dedicated endpoint GET /api/v1/portfolio/mobile
  Future<ApiResponse<MobilePortfolioData>> getMobilePortfolio() async {
    try {
      final response = await _client.get<MobilePortfolioData>(
        ApiConfig.mobilePortfolio,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobilePortfolioData.fromJson(json);
          }
          return MobilePortfolioData.empty();
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<MobilePortfolioData>.error('Failed to load portfolio data: $e');
    }
  }

  /// Fetches real mobile P&L report from dedicated endpoint GET /api/v1/portfolio/mobile/pnl-report
  Future<ApiResponse<MobilePnlReportData>> getMobilePnlReport({String tab = 'Company-wise P&L'}) async {
    try {
      final response = await _client.get<MobilePnlReportData>(
        '${ApiConfig.mobilePnlReport}?tab=${Uri.encodeComponent(tab)}',
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobilePnlReportData.fromJson(json);
          }
          return MobilePnlReportData.empty();
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<MobilePnlReportData>.error('Failed to load P&L report data: $e');
    }
  }

  /// 1. Trade History List & Summary KPIs
  /// Tries mobile endpoint first, then falls back to GET /api/v1/portfolio/trade-history
  Future<ApiResponse<TradeHistoryPageData>> getTradeHistory({
    int page = 0,
    int size = 10,
    String? search,
    String? company,
    String? tradeType,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = _buildTradeHistoryQueryParams(
        page: page,
        size: size,
        search: search,
        company: company,
        tradeType: tradeType,
        status: status,
        startDate: startDate,
        endDate: endDate,
      );

      return await _getWithFallback<TradeHistoryPageData>(
        [
          ApiConfig.mobileTradeHistory,
          ApiConfig.portfolioTradeHistory,
        ],
        queryParams: queryParams,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return TradeHistoryPageData.fromJson(
              json,
              requestedPage: page,
              requestedSize: size,
            );
          }
          return TradeHistoryPageData.empty(size: size);
        },
      );
    } catch (e) {
      return ApiResponse<TradeHistoryPageData>.error('Failed to load trade history: $e');
    }
  }

  /// 2. Single Trade Details & Timeline
  /// Tries mobile endpoint first, then falls back to GET /api/v1/portfolio/trades/{tradeId}
  Future<ApiResponse<TradeDetailData>> getTradeDetails(dynamic tradeId) async {
    try {
      final idStr = Uri.encodeComponent(tradeId.toString());
      return await _getWithFallback<TradeDetailData>(
        [
          ApiConfig.mobileTradeDetails(idStr),
          ApiConfig.portfolioTradeDetails(idStr),
        ],
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return TradeDetailData.fromJson(json);
          }
          throw Exception('Invalid trade detail JSON');
        },
      );
    } catch (e) {
      return ApiResponse<TradeDetailData>.error('Failed to load trade details: $e');
    }
  }

  /// 3. Download Trade History CSV
  /// Tries mobile endpoint first, then falls back to GET /api/v1/portfolio/download/trade-history
  Future<ApiResponse<TradeCsvDownloadResult>> downloadTradeHistoryCsv({
    String? search,
    String? company,
    String? tradeType,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    final queryParams = _buildTradeHistoryQueryParams(
      search: search,
      company: company,
      tradeType: tradeType,
      status: status,
      startDate: startDate,
      endDate: endDate,
    );

    return _downloadCsvWithFallback(
      paths: [
        ApiConfig.mobileTradeHistoryDownload,
        ApiConfig.portfolioTradeHistoryDownload,
      ],
      queryParams: queryParams.isEmpty ? null : queryParams,
      defaultFilename: 'trade_history.csv',
    );
  }

  /// 4. Download Contract / Trade Receipt CSV
  /// Tries mobile endpoint first, then falls back to GET /api/v1/portfolio/download/trade-receipt/{tradeId}
  Future<ApiResponse<TradeCsvDownloadResult>> downloadTradeReceiptCsv(
    dynamic tradeId, {
    required String filenamePrefix,
    String? tradeNo,
  }) async {
    final idStr = Uri.encodeComponent(tradeId.toString());
    final cleanNo = (tradeNo != null && tradeNo.trim().isNotEmpty ? tradeNo.trim() : tradeId.toString())
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return _downloadCsvWithFallback(
      paths: [
        ApiConfig.mobileTradeReceiptDownload(idStr),
        ApiConfig.portfolioTradeReceiptDownload(idStr),
      ],
      defaultFilename: '${filenamePrefix}_$cleanNo.csv',
    );
  }

  Future<ApiResponse<TradeCsvDownloadResult>> _downloadCsvWithFallback({
    required List<String> paths,
    Map<String, dynamic>? queryParams,
    required String defaultFilename,
  }) async {
    int? lastStatus;
    String lastMsg = 'Failed to download CSV';

    for (final path in paths) {
      final resp = await _client.getRaw(
        path,
        queryParams: queryParams,
        requiresAuth: true,
        extraHeaders: const {'Accept': 'text/csv, application/json, */*'},
      );
      if (resp == null) {
        lastMsg = 'Network error while downloading file';
        continue;
      }

      lastStatus = resp.statusCode;
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return ApiResponse<TradeCsvDownloadResult>(
          success: true,
          data: TradeCsvDownloadResult(
            bytes: resp.bodyBytes,
            content: resp.body,
            filename: defaultFilename,
          ),
          statusCode: resp.statusCode,
        );
      }

      lastMsg = resp.body.isNotEmpty
          ? 'Download failed (${resp.statusCode}): ${resp.body}'
          : 'Download failed (${resp.statusCode})';

      final isMissing = resp.statusCode == 404 ||
          resp.statusCode == 405 ||
          (resp.statusCode == 500 && resp.body.contains('No static resource'));
      if (!isMissing) {
        return ApiResponse.error(lastMsg, statusCode: resp.statusCode);
      }
    }

    return ApiResponse.error(lastMsg, statusCode: lastStatus);
  }
}
