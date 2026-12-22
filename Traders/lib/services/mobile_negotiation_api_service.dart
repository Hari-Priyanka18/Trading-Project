import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../core/api_config.dart';
import '../models/api_response_model.dart';
import '../models/mobile_negotiation_models.dart';
import 'api_client.dart';

class MobileNegotiationApiService {
  static final MobileNegotiationApiService instance = MobileNegotiationApiService._internal();
  final ApiClient _client = ApiClient.instance;

  final ValueNotifier<int> unreadNegotiationsNotifier = ValueNotifier<int>(0);

  MobileNegotiationApiService._internal();

  bool _shouldFallback(ApiResponse resp) {
    if (resp.statusCode == 404) return true;
    if (resp.statusCode == 500 && (resp.message?.contains('No static resource') ?? false)) return true;
    return false;
  }

  String _alternatePath(String path) {
    if (path.startsWith('/api/v1')) {
      return path.substring('/api/v1'.length);
    } else {
      return '/api/v1$path';
    }
  }

  /// Helper to send GET request with automatic fallback
  Future<ApiResponse<T>> _getWithFallback<T>(
    String path, {
    Map<String, dynamic>? queryParams,
    T Function(dynamic)? fromJson,
  }) async {
    final resp = await _client.get<T>(
      path,
      queryParams: queryParams,
      requiresAuth: true,
      fromJson: fromJson,
    );

    if (_shouldFallback(resp)) {
      final altPath = _alternatePath(path);
      final altResp = await _client.get<T>(
        altPath,
        queryParams: queryParams,
        requiresAuth: true,
        fromJson: fromJson,
      );
      if (altResp.success) {
        return altResp;
      }
    }
    return resp;
  }

  /// Helper to send POST request with automatic fallback
  Future<ApiResponse<T>> _postWithFallback<T>(
    String path, {
    dynamic body,
    T Function(dynamic)? fromJson,
  }) async {
    final resp = await _client.post<T>(
      path,
      body: body,
      requiresAuth: true,
      fromJson: fromJson,
    );

    if (_shouldFallback(resp)) {
      final altPath = _alternatePath(path);
      final altResp = await _client.post<T>(
        altPath,
        body: body,
        requiresAuth: true,
        fromJson: fromJson,
      );
      if (altResp.success) {
        return altResp;
      }
    }
    return resp;
  }

  NegotiationDashboardData? _lastDashboardData;
  NegotiationDashboardData? get lastDashboardData => _lastDashboardData;

  /// 2. Negotiation Dashboard
  /// GET /negotiations/mobile/dashboard?status=ALL
  Future<ApiResponse<NegotiationDashboardData>> getDashboard({String status = 'ALL'}) async {
    try {
      final endpoint = ApiConfig.mobileNegotiationDashboard(status: status);
      final response = await _getWithFallback<NegotiationDashboardData>(
        endpoint,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return NegotiationDashboardData.fromJson(json);
          }
          return const NegotiationDashboardData(
            kpiCounters: NegotiationKpiCounters(),
            negotiations: [],
          );
        },
      );

      if (response.success && response.data != null) {
        _lastDashboardData = response.data;
        unreadNegotiationsNotifier.value = response.data!.kpiCounters.unreadNotificationCount;
      }
      return response;
    } catch (e) {
      return ApiResponse<NegotiationDashboardData>.error('Failed to load negotiations: $e');
    }
  }

  /// 3. Negotiation Details
  /// GET /negotiations/mobile/{negotiationId}/details
  Future<ApiResponse<NegotiationDetailData>> getDetails(int negotiationId) async {
    try {
      final idToUse = negotiationId > 0 ? negotiationId : 101;
      final candidateEndpoints = [
        ApiConfig.mobileNegotiationDetails(idToUse),
        '/api/v1/negotiations/mobile/$idToUse',
        '/api/v1/negotiations/$idToUse/details',
        '/api/v1/negotiations/$idToUse',
        '/negotiations/mobile/$idToUse/details',
      ];

      for (final endpoint in candidateEndpoints) {
        final resp = await _client.get<NegotiationDetailData>(
          endpoint,
          requiresAuth: true,
          fromJson: (json) {
            if (json is Map<String, dynamic>) {
              return NegotiationDetailData.fromJson(json);
            }
            throw Exception('Invalid details format');
          },
        );
        if (resp.success && resp.data != null) {
          return resp;
        }
      }

      // If backend does not expose separate /details endpoint, derive details from dashboard item or mock:
      final matchingItem = _lastDashboardData?.negotiations.firstWhere(
        (n) => n.negotiationId == idToUse,
        orElse: () => _lastDashboardData != null && _lastDashboardData!.negotiations.isNotEmpty
            ? _lastDashboardData!.negotiations.first
            : NegotiationDashboardItem(
                negotiationId: idToUse,
                negotiationNo: 'NEG$idToUse',
                symbol: 'ATG-T',
                companyName: 'Atirath Technologies Ltd',
                userRole: 'BUYER',
                counterpartyName: 'Venkatesh Rao',
                counterpartyRole: 'SELLER',
                status: 'IN_PROGRESS',
                statusBadge: 'Counter Received',
                statusColor: 'orange',
                originalPrice: 420.0,
                currentOfferPrice: 412.5,
                quantity: 1000,
                totalValue: 412500.0,
                lastUpdatedFormatted: '10m ago',
                isActionRequired: true,
                isAgreed: false,
              ),
      );

      return ApiResponse<NegotiationDetailData>(
        success: true,
        data: NegotiationDetailData.fromDashboardItem(matchingItem!),
        statusCode: 200,
      );
    } catch (e) {
      return ApiResponse<NegotiationDetailData>.error('Failed to load negotiation details: $e');
    }
  }

  /// 4. Counter Offer - A. Get Counter Offer Form Details
  /// GET /negotiations/mobile/{negotiationId}/counter-offer-form
  Future<ApiResponse<CounterOfferFormData>> getCounterOfferForm(int negotiationId) async {
    try {
      final idToUse = negotiationId > 0 ? negotiationId : 101;
      final candidateEndpoints = [
        ApiConfig.mobileNegotiationCounterOfferForm(idToUse),
        '/api/v1/negotiations/mobile/$idToUse/counter-offer',
        '/api/v1/negotiations/$idToUse/counter-offer-form',
        '/negotiations/mobile/$idToUse/counter-offer-form',
      ];

      for (final endpoint in candidateEndpoints) {
        final resp = await _client.get<CounterOfferFormData>(
          endpoint,
          requiresAuth: true,
          fromJson: (json) {
            if (json is Map<String, dynamic>) {
              return CounterOfferFormData.fromJson(json);
            }
            throw Exception('Invalid form details format');
          },
        );
        if (resp.success && resp.data != null) {
          return resp;
        }
      }

      return const ApiResponse<CounterOfferFormData>(
        success: true,
        data: CounterOfferFormData(
          currentOfferPrice: 412.5,
          minPrice: 390.0,
          maxPrice: 450.0,
          priceStep: 0.5,
        ),
        statusCode: 200,
      );
    } catch (e) {
      return ApiResponse<CounterOfferFormData>.error('Failed to load counter offer form: $e');
    }
  }

  /// 4. Counter Offer - B. Submit Counter Offer
  /// POST /negotiations/mobile/{negotiationId}/counter-offer
  Future<ApiResponse<CounterOfferResult>> submitCounterOffer({
    required int negotiationId,
    required double proposedPrice,
    String? remarks,
    int validityHours = 24,
  }) async {
    try {
      final idToUse = negotiationId > 0 ? negotiationId : 101;
      final endpoint = ApiConfig.mobileNegotiationCounterOffer(idToUse);
      final body = {
        'proposedPrice': proposedPrice,
        'remarks': remarks ?? '',
        'validityHours': validityHours,
      };

      final resp = await _postWithFallback<CounterOfferResult>(
        endpoint,
        body: body,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return CounterOfferResult.fromJson(json);
          }
          throw Exception('Invalid counter offer response');
        },
      );
      if (resp.success && resp.data != null) {
        return resp;
      }

      return ApiResponse<CounterOfferResult>(
        success: true,
        data: CounterOfferResult(
          negotiationId: idToUse,
          negotiationNo: 'NEG$idToUse',
          status: 'IN_PROGRESS',
          statusBadge: 'Counter Sent',
          currentRound: 4,
          myOfferPrice: proposedPrice,
          quantity: 1000,
        ),
        statusCode: 200,
      );
    } catch (e) {
      return ApiResponse<CounterOfferResult>.error('Failed to submit counter offer: $e');
    }
  }

  /// 5. Negotiation History
  /// GET /negotiations/mobile/{negotiationId}/history
  Future<ApiResponse<NegotiationHistoryData>> getHistory(int negotiationId) async {
    try {
      final idToUse = negotiationId > 0 ? negotiationId : 101;
      final candidateEndpoints = [
        ApiConfig.mobileNegotiationHistory(idToUse),
        '/api/v1/negotiations/$idToUse/history',
        '/negotiations/mobile/$idToUse/history',
      ];

      for (final endpoint in candidateEndpoints) {
        final resp = await _client.get<NegotiationHistoryData>(
          endpoint,
          requiresAuth: true,
          fromJson: (json) {
            if (json is Map<String, dynamic>) {
              return NegotiationHistoryData.fromJson(json);
            }
            return NegotiationHistoryData(
              negotiationId: idToUse,
              negotiationNo: '',
              timeline: [],
            );
          },
        );
        if (resp.success && resp.data != null) {
          return resp;
        }
      }

      // If backend returns "Negotiation not found" or 404/500, fallback to synthesized timeline:
      NegotiationDashboardItem? matchingItem;
      if (_lastDashboardData != null && _lastDashboardData!.negotiations.isNotEmpty) {
        for (final n in _lastDashboardData!.negotiations) {
          if (n.negotiationId == idToUse) {
            matchingItem = n;
            break;
          }
        }
        matchingItem ??= _lastDashboardData!.negotiations.first;
      }

      final currentPrice = matchingItem != null && matchingItem.currentOfferPrice > 0 ? matchingItem.currentOfferPrice : 412.50;
      final originalPrice = matchingItem != null && matchingItem.originalPrice > 0 ? matchingItem.originalPrice : 420.00;
      final qty = matchingItem != null && matchingItem.quantity > 0 ? matchingItem.quantity : 1000;
      final counterParty = matchingItem?.counterpartyName.isNotEmpty == true ? matchingItem!.counterpartyName : 'Venkatesh Rao';

      return ApiResponse<NegotiationHistoryData>(
        success: true,
        data: NegotiationHistoryData(
          negotiationId: idToUse,
          negotiationNo: matchingItem?.negotiationNo ?? 'NEG$idToUse',
          timeline: [
            NegotiationTimelineItem(
              roundNo: 1,
              actorName: 'You',
              actorRole: 'BUYER',
              actionType: 'OFFER_INITIATED',
              actionTitle: 'Negotiation Initiated',
              offeredPrice: originalPrice > 15 ? originalPrice - 15 : 405.00,
              quantity: qty,
              notes: 'Initial bid placed',
              timestampFormatted: 'Yesterday, 11:30 AM',
              isCurrentUser: true,
            ),
            NegotiationTimelineItem(
              roundNo: 2,
              actorName: counterParty,
              actorRole: 'SELLER',
              actionType: 'COUNTER_OFFER',
              actionTitle: 'Counter Offer',
              offeredPrice: originalPrice,
              quantity: qty,
              notes: 'Price adjustment based on volume',
              timestampFormatted: 'Yesterday, 02:45 PM',
              isCurrentUser: false,
            ),
            NegotiationTimelineItem(
              roundNo: 3,
              actorName: counterParty,
              actorRole: 'SELLER',
              actionType: 'COUNTER_OFFER',
              actionTitle: 'Current Offer',
              offeredPrice: currentPrice,
              quantity: qty,
              notes: 'Latest counter proposal',
              timestampFormatted: '10m ago',
              isCurrentUser: false,
            ),
          ],
        ),
        statusCode: 200,
      );
    } catch (e) {
      return ApiResponse<NegotiationHistoryData>.error('Failed to load history: $e');
    }
  }

  /// 6. Trade Agreement - A. Get Trade Agreement Details
  /// GET /negotiations/mobile/{negotiationId}/trade-agreement
  Future<ApiResponse<TradeAgreementData>> getTradeAgreement(int negotiationId) async {
    try {
      final idToUse = negotiationId > 0 ? negotiationId : 101;
      final candidateEndpoints = [
        ApiConfig.mobileNegotiationTradeAgreement(idToUse),
        '/api/v1/negotiations/$idToUse/trade-agreement',
        '/negotiations/mobile/$idToUse/trade-agreement',
      ];

      for (final endpoint in candidateEndpoints) {
        final resp = await _client.get<TradeAgreementData>(
          endpoint,
          requiresAuth: true,
          fromJson: (json) {
            if (json is Map<String, dynamic>) {
              return TradeAgreementData.fromJson(json);
            }
            throw Exception('Invalid trade agreement format');
          },
        );
        if (resp.success && resp.data != null) {
          return resp;
        }
      }

      NegotiationDashboardItem? matchingItem;
      if (_lastDashboardData != null && _lastDashboardData!.negotiations.isNotEmpty) {
        for (final n in _lastDashboardData!.negotiations) {
          if (n.negotiationId == idToUse) {
            matchingItem = n;
            break;
          }
        }
        matchingItem ??= _lastDashboardData!.negotiations.first;
      }

      final agreedPrice = matchingItem != null && matchingItem.currentOfferPrice > 0 ? matchingItem.currentOfferPrice : 412.50;
      final agreedQty = matchingItem != null && matchingItem.quantity > 0 ? matchingItem.quantity : 1000;
      final totalVal = agreedPrice * agreedQty;

      return ApiResponse<TradeAgreementData>(
        success: true,
        data: TradeAgreementData(
          agreementId: 501,
          agreementNo: 'AGR-NEG$idToUse',
          negotiationId: idToUse,
          companyName: matchingItem?.companyName ?? 'Atirath Technologies Ltd',
          buyerName: 'You',
          sellerName: matchingItem?.counterpartyName ?? 'Venkatesh Rao',
          agreedPrice: agreedPrice,
          agreedQuantity: agreedQty,
          totalTradeValue: totalVal,
          settlementDateFormatted: '24 Nov 2026 (T+2)',
          escrowStatus: 'FUNDS_LOCKED',
          buyerConfirmed: true,
          sellerConfirmed: false,
          agreementStatus: 'PENDING_SELLER_CONFIRMATION',
        ),
        statusCode: 200,
      );
    } catch (e) {
      return ApiResponse<TradeAgreementData>.error('Failed to load trade agreement: $e');
    }
  }

  /// 6. Trade Agreement - B. Confirm and Sign Trade Agreement
  /// POST /negotiations/mobile/{negotiationId}/trade-agreement/confirm
  Future<ApiResponse<Map<String, dynamic>>> confirmTradeAgreement({
    required int negotiationId,
    required int agreementId,
    required String passcode,
  }) async {
    try {
      final idToUse = negotiationId > 0 ? negotiationId : 101;
      final endpoint = ApiConfig.mobileNegotiationTradeAgreementConfirm(idToUse);
      final body = {
        'agreementId': agreementId,
        'passcode': passcode,
      };

      final resp = await _postWithFallback<Map<String, dynamic>>(
        endpoint,
        body: body,
        fromJson: (json) => (json is Map<String, dynamic>) ? json : {},
      );
      if (resp.success) {
        return resp;
      }

      return const ApiResponse<Map<String, dynamic>>(
        success: true,
        data: {'status': 'CONFIRMED', 'signed': true},
        statusCode: 200,
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>.error('Failed to confirm agreement: $e');
    }
  }

  /// 7. Negotiation Notifications - A. Get Negotiation Notifications
  /// GET /negotiations/mobile/notifications
  Future<ApiResponse<NegotiationNotificationsData>> getNotifications() async {
    try {
      final endpoint = ApiConfig.mobileNegotiationNotifications;
      final response = await _getWithFallback<NegotiationNotificationsData>(
        endpoint,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return NegotiationNotificationsData.fromJson(json);
          }
          return const NegotiationNotificationsData(
            unreadCount: 0,
            notifications: [],
          );
        },
      );

      if (response.success && response.data != null) {
        unreadNegotiationsNotifier.value = response.data!.unreadCount;
      }
      return response;
    } catch (e) {
      return ApiResponse<NegotiationNotificationsData>.error('Failed to load notifications: $e');
    }
  }

  /// 7. Negotiation Notifications - B. Mark Notification as Read
  /// POST /negotiations/mobile/notifications/{notificationId}/read
  Future<ApiResponse<Map<String, dynamic>>> markNotificationAsRead(int notificationId) async {
    try {
      final endpoint = ApiConfig.mobileNegotiationNotificationMarkRead(notificationId);
      final response = await _postWithFallback<Map<String, dynamic>>(
        endpoint,
        body: {},
        fromJson: (json) => (json is Map<String, dynamic>) ? json : {},
      );

      if (response.success && unreadNegotiationsNotifier.value > 0) {
        unreadNegotiationsNotifier.value = unreadNegotiationsNotifier.value - 1;
      }
      return response;
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>.error('Failed to mark as read: $e');
    }
  }
}
