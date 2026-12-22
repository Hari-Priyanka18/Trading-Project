import '../core/api_config.dart';
import '../models/api_response_model.dart';
import '../models/mobile_portfolio_models.dart';
import '../models/mobile_trade_models.dart';
import 'api_client.dart';
import 'mobile_portfolio_api_service.dart';

class MobileTradeApiService {
  static final MobileTradeApiService instance = MobileTradeApiService._internal();
  final ApiClient _client = ApiClient.instance;

  MobileTradeApiService._internal();

  /// Fetches real-time trade terminal metrics, cash balance, and holdings for a stock symbol
  Future<ApiResponse<MobileTradeTerminalData>> getTerminal([String? symbol]) async {
    try {
      final endpoint = ApiConfig.mobileTradeTerminal(symbol);
      final response = await _client.get<MobileTradeTerminalData>(
        endpoint,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileTradeTerminalData.fromJson(json);
          }
          throw Exception('Invalid trade terminal JSON response');
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<MobileTradeTerminalData>.error('Failed to load trade terminal: $e');
    }
  }

  /// Places a buy or sell order through the mobile trading API
  Future<ApiResponse<MobileOrderConfirmationData>> placeOrder({
    required String symbol,
    required String side,
    required int quantity,
    required double price,
    String orderType = 'LIMIT',
    String validity = 'DAY_ORDER',
  }) async {
    try {
      final payload = {
        'symbol': symbol,
        'side': side.toUpperCase(),
        'orderType': orderType.toUpperCase(),
        'quantity': quantity,
        'price': price,
        'validity': validity,
        'acceptTerms': true,
      };

      final response = await _client.post<MobileOrderConfirmationData>(
        ApiConfig.mobileTradeOrders,
        body: payload,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileOrderConfirmationData.fromJson(json);
          }
          throw Exception('Invalid order confirmation JSON response');
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<MobileOrderConfirmationData>.error('Failed to submit order: $e');
    }
  }

  /// Fetches real-time mobile order lifecycle data and progress stepper
  Future<ApiResponse<MobileOrderLifecycleData>> getOrderLifecycle({int? orderId, String? orderNo}) async {
    try {
      final endpoints = <String>[];
      if (orderId != null && orderId > 0) {
        endpoints.add(ApiConfig.mobileOrderLifecycle(orderId));
        endpoints.add(ApiConfig.mobileOrderStatus(orderId));
      }
      if (orderNo != null && orderNo.isNotEmpty) {
        endpoints.add(ApiConfig.mobileOrderStatusByNoLifecycle(orderNo));
        endpoints.add(ApiConfig.mobileOrderStatusByNo(orderNo));
      }
      if (endpoints.isEmpty) {
        endpoints.add(ApiConfig.mobileOrderLifecycle(0));
      }

      ApiResponse<MobileOrderLifecycleData>? lastResponse;
      for (final endpoint in endpoints) {
        final response = await _client.get<MobileOrderLifecycleData>(
          endpoint,
          requiresAuth: true,
          fromJson: (json) {
            if (json is Map<String, dynamic>) {
              return MobileOrderLifecycleData.fromJson(json);
            }
            throw Exception('Invalid order lifecycle JSON response');
          },
        );
        if (response.success && response.data != null) {
          return response;
        }
        lastResponse = response;
      }
      return lastResponse ?? ApiResponse<MobileOrderLifecycleData>.error('Failed to load order lifecycle');
    } catch (e) {
      return ApiResponse<MobileOrderLifecycleData>.error('Failed to load order lifecycle: $e');
    }
  }

  /// Fetches mobile my-orders list with real database records and status tab counts
  Future<ApiResponse<MobileMyOrdersData>> getMobileMyOrders({
    String tab = 'ALL',
    int page = 1,
    int size = 100,
    bool fetchAllPages = true,
  }) async {
    try {
      final endpoint = '${ApiConfig.mobileMyOrders}?tab=${Uri.encodeComponent(tab)}&page=$page&size=$size';
      final response = await _client.get<MobileMyOrdersData>(
        endpoint,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileMyOrdersData.fromJson(json);
          }
          if (json is List) {
            final orders = json
                .whereType<Map<String, dynamic>>()
                .map((o) => MobileOrderCardData.fromJson(o))
                .toList();
            return MobileMyOrdersData(
              tabCounts: const {},
              orders: orders,
              totalOrders: orders.length,
              currentPage: 1,
              totalPages: 1,
            );
          }
          throw Exception('Invalid my-orders JSON response');
        },
      );

      if (fetchAllPages &&
          page == 1 &&
          response.success &&
          response.data != null &&
          response.data!.totalPages > 1) {
        final allOrders = List<MobileOrderCardData>.from(response.data!.orders);
        for (int p = 2; p <= response.data!.totalPages; p++) {
          final nextResp = await getMobileMyOrders(
            tab: tab,
            page: p,
            size: size,
            fetchAllPages: false,
          );
          if (nextResp.success && nextResp.data != null) {
            allOrders.addAll(nextResp.data!.orders);
          }
        }
        return ApiResponse<MobileMyOrdersData>.success(
          MobileMyOrdersData(
            tabCounts: response.data!.tabCounts,
            orders: allOrders,
            totalOrders: allOrders.length,
            currentPage: 1,
            totalPages: response.data!.totalPages,
          ),
        );
      }

      return response;
    } catch (e) {
      return ApiResponse<MobileMyOrdersData>.error('Failed to load my-orders: $e');
    }
  }

  /// Fetches complete DB user orders list from GET /api/v1/trade/orders
  Future<ApiResponse<List<MobileOrderCardData>>> getTradeOrders() async {
    try {
      final response = await _client.get<List<MobileOrderCardData>>(
        ApiConfig.tradeOrders,
        requiresAuth: true,
        fromJson: (json) {
          if (json is List) {
            return json
                .whereType<Map<String, dynamic>>()
                .map((o) => MobileOrderCardData.fromJson(o))
                .toList();
          }
          if (json is Map<String, dynamic>) {
            final raw = (json['orders'] ?? json['content'] ?? json['data']) as List? ?? [];
            return raw
                .whereType<Map<String, dynamic>>()
                .map((o) => MobileOrderCardData.fromJson(o))
                .toList();
          }
          return const <MobileOrderCardData>[];
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<List<MobileOrderCardData>>.error('Failed to load trade orders: $e');
    }
  }

  /// Merges and deduplicates orders from mobile my-orders, trade orders, and portfolio orders.
  /// Returns null when none of the sources returned a valid payload.
  static List<MobileOrderCardData>? mergeOrderSources({
    required ApiResponse<MobileMyOrdersData> myOrdersResp,
    required ApiResponse<List<MobileOrderCardData>> tradeOrdersResp,
    required ApiResponse<MobilePortfolioData> portfolioResp,
  }) {
    final hasOrderSource = (myOrdersResp.success && myOrdersResp.data != null) ||
        (tradeOrdersResp.success && tradeOrdersResp.data != null) ||
        (portfolioResp.success &&
            portfolioResp.data != null &&
            portfolioResp.data!.orders.isNotEmpty);

    if (!hasOrderSource) return null;

    final merged = <MobileOrderCardData>[];
    final seenKeys = <String>{};

    String keyFor(int orderId, String orderNo) =>
        orderId > 0 ? 'id:$orderId' : 'no:${orderNo.trim().toUpperCase()}';

    void addIfMissing(MobileOrderCardData card) {
      final key = keyFor(card.orderId, card.orderNo);
      if (key == 'no:' || seenKeys.contains(key)) return;
      seenKeys.add(key);
      merged.add(card);
    }

    if (myOrdersResp.success && myOrdersResp.data != null) {
      for (final o in myOrdersResp.data!.orders) {
        addIfMissing(o);
      }
    }

    if (tradeOrdersResp.success && tradeOrdersResp.data != null) {
      for (final o in tradeOrdersResp.data!) {
        addIfMissing(o);
      }
    }

    if (portfolioResp.success && portfolioResp.data != null) {
      for (final o in portfolioResp.data!.orders) {
        addIfMissing(MobileOrderCardData(
          orderId: o.orderId,
          orderNo: o.orderNo,
          symbol: o.symbol,
          companyName: o.companyName,
          side: o.orderSide,
          orderType: 'LIMIT',
          quantity: o.quantity,
          price: o.price,
          orderValue: o.orderValue,
          status: o.status,
          statusBadge: '',
          statusColor: 'blue',
          orderDateFormatted: o.placedAt,
          canCancel: false,
          canModify: false,
        ));
      }
    }

    return merged;
  }

  /// Fetches and merges all user orders using the same sources as MyOrdersScreen.
  Future<List<MobileOrderCardData>?> getMergedOrders() async {
    final results = await Future.wait([
      getMobileMyOrders(size: 100),
      getTradeOrders(),
      MobilePortfolioApiService.instance.getMobilePortfolio(),
    ]);

    return mergeOrderSources(
      myOrdersResp: results[0] as ApiResponse<MobileMyOrdersData>,
      tradeOrdersResp: results[1] as ApiResponse<List<MobileOrderCardData>>,
      portfolioResp: results[2] as ApiResponse<MobilePortfolioData>,
    );
  }

  /// Screen 2: Fetches lightweight Buy Shares form data for a symbol
  Future<ApiResponse<MobileBuyFormData>> getBuyForm(String symbol) async {
    try {
      final endpoint = ApiConfig.mobileTradeBuy(symbol);
      final response = await _client.get<MobileBuyFormData>(
        endpoint,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileBuyFormData.fromJson(json);
          }
          throw Exception('Invalid buy form JSON response');
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<MobileBuyFormData>.error('Failed to load buy form: $e');
    }
  }

  /// Screen 3: Fetches lightweight Sell Shares form data for a symbol
  Future<ApiResponse<MobileSellFormData>> getSellForm(String symbol) async {
    try {
      final endpoint = ApiConfig.mobileTradeSell(symbol);
      final response = await _client.get<MobileSellFormData>(
        endpoint,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileSellFormData.fromJson(json);
          }
          throw Exception('Invalid sell form JSON response');
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<MobileSellFormData>.error('Failed to load sell form: $e');
    }
  }

  /// Screen 4: Calculates real-time charges, fee breakdown, and estimated settlement date for Order Review
  Future<ApiResponse<MobileOrderReviewData>> reviewOrder({
    required String symbol,
    required String side,
    required int quantity,
    required double price,
    String orderType = 'LIMIT',
  }) async {
    try {
      final payload = {
        'symbol': symbol,
        'side': side.toUpperCase(),
        'orderType': orderType.toUpperCase(),
        'quantity': quantity,
        'price': price,
        'acceptTerms': true,
      };

      final response = await _client.post<MobileOrderReviewData>(
        ApiConfig.mobileTradeReview,
        body: payload,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileOrderReviewData.fromJson(json);
          }
          throw Exception('Invalid order review JSON response');
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<MobileOrderReviewData>.error('Failed to review order: $e');
    }
  }

  /// Screen 8: Fetches compact Order Information & Trade Status breakdown for OrderDetailsScreen
  Future<ApiResponse<MobileOrderDetailData>> getOrderDetails({int? orderId, String? orderNo}) async {
    try {
      final endpoint = (orderNo != null && orderNo.isNotEmpty)
          ? ApiConfig.mobileOrderStatusByNoDetail(orderNo)
          : ApiConfig.mobileOrderDetail(orderId ?? 0);
      final response = await _client.get<MobileOrderDetailData>(
        endpoint,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileOrderDetailData.fromJson(json);
          }
          throw Exception('Invalid order detail JSON response');
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<MobileOrderDetailData>.error('Failed to load order details: $e');
    }
  }
}
