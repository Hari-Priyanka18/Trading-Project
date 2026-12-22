import 'package:flutter/foundation.dart';
import '../core/api_config.dart';
import '../models/api_response_model.dart';
import '../models/mobile_escrow_models.dart';
import 'api_client.dart';

class MobileEscrowApiService {
  static final MobileEscrowApiService instance = MobileEscrowApiService._internal();
  final ApiClient _client = ApiClient.instance;

  final ValueNotifier<EscrowDashboardData?> dashboardNotifier =
      ValueNotifier<EscrowDashboardData?>(null);

  MobileEscrowApiService._internal();

  /// Helper to send GET request trying multiple candidate endpoints from Swagger specs
  Future<ApiResponse<T>> _getMultiPaths<T>(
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
      // If server returned 404 Not Found or 500 static resource error, try next alias path
      final isNotFound = resp.statusCode == 404 ||
          (resp.statusCode == 500 && (resp.message?.contains('No static resource') ?? false));
      if (!isNotFound && resp.statusCode != null && resp.statusCode != 0) {
        if (resp.success) return resp;
      }
    }
    return lastResp ?? ApiResponse<T>.error('Endpoint not found');
  }

  /// Helper to send POST request trying multiple candidate endpoints from Swagger specs
  Future<ApiResponse<T>> _postMultiPaths<T>(
    List<String> paths, {
    dynamic body,
    T Function(dynamic)? fromJson,
  }) async {
    ApiResponse<T>? lastResp;
    for (final path in paths) {
      final resp = await _client.post<T>(
        path,
        body: body,
        requiresAuth: true,
        fromJson: fromJson,
      );
      if (resp.success) {
        return resp;
      }
      lastResp = resp;
      final isNotFound = resp.statusCode == 404 ||
          (resp.statusCode == 500 && (resp.message?.contains('No static resource') ?? false));
      if (!isNotFound && resp.statusCode != null && resp.statusCode != 0) {
        return resp;
      }
    }
    return lastResp ?? ApiResponse<T>.error('Endpoint not found');
  }

  /// 1. Escrow Dashboard (Screen 1)
  /// Fetches from GET /api/v1/escrow/mobile/dashboard and cross-verifies against
  /// paginated GET /api/v1/escrow/dashboard so all active & settled rows are loaded without truncation.
  Future<ApiResponse<EscrowDashboardData>> getEscrowDashboard() async {
    try {
      final paths = [
        ApiConfig.mobileEscrowDashboard,
        '/api/v1/mobile/escrow/dashboard',
        '/escrow/mobile/dashboard',
        '/mobile/escrow/dashboard',
      ];
      final results = await Future.wait<dynamic>([
        _getMultiPaths<EscrowDashboardData>(
          paths,
          fromJson: (json) => EscrowDashboardData.fromJson(json),
        ),
        _fetchFullEscrowDashboardFromBackend(),
      ]);

      final mobileResponse = results[0] as ApiResponse<EscrowDashboardData>;
      final fullResponse = results[1] as ApiResponse<EscrowDashboardData>?;

      ApiResponse<EscrowDashboardData> finalResponse;
      if (fullResponse != null && fullResponse.success && fullResponse.data != null) {
        final merged = _mergeDashboards(
          full: fullResponse.data!,
          mobile: mobileResponse.success ? mobileResponse.data : null,
        );
        finalResponse = ApiResponse<EscrowDashboardData>.success(
          merged,
          message: fullResponse.message ?? mobileResponse.message,
          statusCode: fullResponse.statusCode ?? mobileResponse.statusCode,
        );
      } else {
        finalResponse = mobileResponse;
      }

      if (finalResponse.success && finalResponse.data != null) {
        dashboardNotifier.value = finalResponse.data;
      }
      return finalResponse;
    } catch (e) {
      return ApiResponse<EscrowDashboardData>.error('Failed to load escrow dashboard: $e');
    }
  }

  Future<ApiResponse<EscrowDashboardData>?> _fetchFullEscrowDashboardFromBackend() async {
    try {
      final allRows = <Map<String, dynamic>>[];
      int currentPage = 1;
      int totalPages = 1;

      while (currentPage <= totalPages) {
        final resp = await _client.get<Map<String, dynamic>>(
          '${ApiConfig.escrowDashboard}?tab=ALL&page=$currentPage&size=100',
          requiresAuth: true,
          fromJson: (json) => json is Map<String, dynamic> ? json : <String, dynamic>{},
        );
        if (!resp.success || resp.data == null) {
          if (currentPage == 1) return null;
          break;
        }
        final data = resp.data!;
        final txObj = data['transactions'];
        if (txObj is! Map<String, dynamic>) {
          return null;
        }
        final content = txObj['content'];
        if (content is List) {
          for (final item in content) {
            if (item is Map<String, dynamic>) {
              allRows.add(item);
            }
          }
        }
        totalPages = (txObj['totalPages'] is num) ? (txObj['totalPages'] as num).toInt() : 1;
        if (totalPages < 1) totalPages = 1;
        currentPage++;
        if (currentPage > 20) break;
      }

      final activeEscrows = <ActiveEscrowItem>[];
      final recentlySettled = <RecentlySettledItem>[];
      int pendingFundingCount = 0;
      int inTransferCount = 0;

      for (final row in allRows) {
        final escrowId = (row['escrowId'] ?? row['id'] ?? '').toString().trim();
        final tradeId = (row['tradeId'] ?? '').toString().trim();
        final companyName = (row['companyName'] ?? row['company'] ?? '').toString().trim();
        final buyerName = (row['buyerName'] ?? '').toString().trim();
        final sellerName = (row['sellerName'] ?? '').toString().trim();
        final shares = (row['quantity'] is num)
            ? (row['quantity'] as num).toInt()
            : (int.tryParse(row['sharesCount']?.toString() ?? '0') ?? 0);
        final price = _parseNum(row['pricePerShare'] ?? row['price']);
        final tradeValue = _parseNum(row['tradeValue'] ?? row['amount']);
        final rawStatus = (row['currentStatus'] ?? row['status'] ?? 'Pending Funding').toString().trim();
        final upperStatus = rawStatus.toUpperCase();
        final createdOn = (row['createdOn'] ?? '').toString().trim();
        final expectedSettlement = (row['expectedSettlement'] ?? createdOn).toString().trim();

        final formattedPrice = _formatInr(price);
        final formattedAmount = _formatInr(tradeValue);

        if (upperStatus == 'COMPLETED' || upperStatus == 'SETTLED' || upperStatus == 'RELEASED') {
          recentlySettled.add(
            RecentlySettledItem(
              settlementId: tradeId.isNotEmpty ? tradeId : escrowId,
              escrowId: escrowId,
              companyName: companyName,
              sharesCount: shares,
              totalAmount: formattedAmount,
              settledAt: expectedSettlement.isNotEmpty ? expectedSettlement : createdOn,
              statusBadge: 'SETTLED',
            ),
          );
          continue;
        }

        if (upperStatus.contains('CANCEL') || upperStatus.contains('REJECT') || upperStatus.contains('FAIL') || upperStatus.contains('REFUND')) {
          continue;
        }

        if (upperStatus.contains('PENDING') || upperStatus == 'CREATED') {
          pendingFundingCount++;
        } else if (upperStatus.contains('TRANSFER')) {
          inTransferCount++;
        }

        String counterparty;
        if (buyerName.contains('(You)') && sellerName.isNotEmpty) {
          counterparty = sellerName;
        } else if (sellerName.contains('(You)') && buyerName.isNotEmpty) {
          counterparty = buyerName;
        } else if (sellerName.isNotEmpty && sellerName != 'Counterparty') {
          counterparty = sellerName;
        } else {
          counterparty = buyerName;
        }

        final statusBadge = upperStatus.replaceAll(' ', '_');
        int stepIndex = 2;
        if (upperStatus.contains('TRANSFER')) {
          stepIndex = 6;
        } else if (upperStatus.contains('LOCK')) {
          stepIndex = 5;
        } else if (upperStatus.contains('ESCROW') || upperStatus.contains('BLOCK')) {
          stepIndex = 3;
        }

        activeEscrows.add(
          ActiveEscrowItem(
            escrowId: escrowId,
            companyName: companyName,
            sharesCount: shares,
            pricePerShare: formattedPrice,
            totalAmount: formattedAmount,
            statusBadge: statusBadge,
            statusLabel: rawStatus,
            counterpartyName: counterparty,
            settlementDeadline: expectedSettlement,
            currentStepIndex: stepIndex,
            totalSteps: 7,
          ),
        );
      }

      return ApiResponse<EscrowDashboardData>.success(
        EscrowDashboardData(
          activeEscrowFormatted: '${activeEscrows.length}',
          pendingFundingFormatted: '$pendingFundingCount',
          inTransferFormatted: '$inTransferCount',
          settledMtdFormatted: '${recentlySettled.length}',
          activeEscrows: activeEscrows,
          recentlySettled: recentlySettled,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  EscrowDashboardData _mergeDashboards({
    required EscrowDashboardData full,
    EscrowDashboardData? mobile,
  }) {
    if (mobile == null) return full;

    final seenActive = <String>{
      for (final e in full.activeEscrows)
        if (e.escrowId.trim().isNotEmpty) e.escrowId.trim().toUpperCase(),
    };
    final mergedActive = List<ActiveEscrowItem>.from(full.activeEscrows);
    for (final e in mobile.activeEscrows) {
      final key = e.escrowId.trim().toUpperCase();
      if (key.isEmpty || seenActive.add(key)) {
        mergedActive.add(e);
      }
    }

    final seenSettledIds = <String>{};
    final seenSettledFallback = <String>{};
    for (final s in full.recentlySettled) {
      final esc = s.escrowId.trim().toUpperCase();
      final setId = s.settlementId.trim().toUpperCase();
      if (esc.isNotEmpty) seenSettledIds.add(esc);
      if (setId.isNotEmpty) seenSettledIds.add(setId);
      seenSettledFallback.add(
        '${s.companyName.trim().toLowerCase()}|${s.sharesCount}|${s.totalAmount.trim()}',
      );
    }
    final mergedSettled = List<RecentlySettledItem>.from(full.recentlySettled);
    for (final s in mobile.recentlySettled) {
      final esc = s.escrowId.trim().toUpperCase();
      final setId = s.settlementId.trim().toUpperCase();
      final fallbackKey =
          '${s.companyName.trim().toLowerCase()}|${s.sharesCount}|${s.totalAmount.trim()}';
      final isDuplicateById =
          (esc.isNotEmpty && seenSettledIds.contains(esc)) ||
          (setId.isNotEmpty && seenSettledIds.contains(setId));
      final isDuplicateByFallback =
          esc.isEmpty && setId.isEmpty && seenSettledFallback.contains(fallbackKey);
      if (isDuplicateById || isDuplicateByFallback) {
        continue;
      }
      if (esc.isNotEmpty) seenSettledIds.add(esc);
      if (setId.isNotEmpty) seenSettledIds.add(setId);
      seenSettledFallback.add(fallbackKey);
      mergedSettled.add(s);
    }

    int pendingFundingCount = 0;
    int inTransferCount = 0;
    for (final e in mergedActive) {
      final s = '${e.statusBadge} ${e.statusLabel}'.toUpperCase();
      if (s.contains('PENDING') || s == 'CREATED') {
        pendingFundingCount++;
      } else if (s.contains('TRANSFER')) {
        inTransferCount++;
      }
    }

    return EscrowDashboardData(
      activeEscrowFormatted: '${mergedActive.length}',
      pendingFundingFormatted: '$pendingFundingCount',
      inTransferFormatted: '$inTransferCount',
      settledMtdFormatted: '${mergedSettled.length}',
      activeEscrows: mergedActive,
      recentlySettled: mergedSettled,
    );
  }

  double _parseNum(dynamic raw) {
    if (raw is num) return raw.toDouble();
    if (raw == null) return 0.0;
    final cleaned = raw.toString().replaceAll(RegExp(r'[^0-9.\-]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  String _formatInr(double value) {
    final isNeg = value < 0;
    final absVal = value.abs();
    final hasDecimals = (absVal - absVal.truncateToDouble()).abs() >= 0.005;
    final fixed = hasDecimals ? absVal.toStringAsFixed(2) : absVal.round().toString();
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? '.${parts[1]}' : '';

    String formattedInt;
    if (intPart.length <= 3) {
      formattedInt = intPart;
    } else {
      final lastThree = intPart.substring(intPart.length - 3);
      final remaining = intPart.substring(0, intPart.length - 3);
      final buf = StringBuffer();
      for (int i = 0; i < remaining.length; i++) {
        if (i > 0 && (remaining.length - i) % 2 == 0) {
          buf.write(',');
        }
        buf.write(remaining[i]);
      }
      buf.write(',');
      buf.write(lastThree);
      formattedInt = buf.toString();
    }
    return '${isNeg ? '-' : ''}₹$formattedInt$decPart';
  }

  /// 2. Escrow Details (Screen 2)
  /// GET /api/v1/escrow/mobile/{escrowId}/details
  /// GET /api/v1/escrow/mobile/details/{escrowId}
  /// GET /api/v1/mobile/escrow/details/{escrowId}
  /// GET /api/v1/mobile/escrow/{escrowId}/details
  Future<ApiResponse<EscrowDetailsData>> getEscrowDetails(String escrowId) async {
    try {
      final cleanId = Uri.encodeComponent(escrowId.trim());
      final paths = [
        ApiConfig.mobileEscrowDetails(cleanId),
        '/api/v1/escrow/mobile/details/$cleanId',
        '/api/v1/mobile/escrow/details/$cleanId',
        '/api/v1/mobile/escrow/$cleanId/details',
        '/escrow/mobile/$cleanId/details',
        '/mobile/escrow/$cleanId/details',
      ];
      return await _getMultiPaths<EscrowDetailsData>(
        paths,
        fromJson: (json) => EscrowDetailsData.fromJson(
          json is Map<String, dynamic> ? json : {},
        ),
      );
    } catch (e) {
      return ApiResponse<EscrowDetailsData>.error('Failed to load escrow details: $e');
    }
  }

  /// 3. Fund Escrow – Form Details (Screen 3)
  /// GET /api/v1/escrow/mobile/{escrowId}/fund-form
  /// GET /api/v1/mobile/escrow/fund-form/{escrowId}
  /// GET /api/v1/escrow/mobile/fund-form/{escrowId}
  /// GET /api/v1/mobile/escrow/{escrowId}/fund-form
  Future<ApiResponse<FundEscrowFormData>> getFundForm(String escrowId) async {
    try {
      final cleanId = Uri.encodeComponent(escrowId.trim());
      final paths = [
        ApiConfig.mobileEscrowFundForm(cleanId),
        '/api/v1/mobile/escrow/fund-form/$cleanId',
        '/api/v1/escrow/mobile/fund-form/$cleanId',
        '/api/v1/mobile/escrow/$cleanId/fund-form',
        '/escrow/mobile/$cleanId/fund-form',
        '/mobile/escrow/$cleanId/fund-form',
      ];
      return await _getMultiPaths<FundEscrowFormData>(
        paths,
        fromJson: (json) => FundEscrowFormData.fromJson(
          json is Map<String, dynamic> ? json : {},
        ),
      );
    } catch (e) {
      return ApiResponse<FundEscrowFormData>.error('Failed to load fund escrow form: $e');
    }
  }

  /// 4. Fund Escrow – Proceed Payment (Screen 4)
  /// POST /api/v1/escrow/mobile/{escrowId}/proceed-payment
  /// POST /api/v1/mobile/escrow/{escrowId}/proceed-payment
  /// POST /api/v1/mobile/escrow/proceed-payment/{escrowId}
  /// POST /api/v1/escrow/mobile/proceed-payment/{escrowId}
  Future<ApiResponse<PaymentConfirmationData>> proceedPayment(
    String escrowId,
    ProceedPaymentRequest request,
  ) async {
    try {
      final cleanId = Uri.encodeComponent(escrowId.trim());
      final paths = [
        ApiConfig.mobileEscrowProceedPayment(cleanId),
        '/api/v1/mobile/escrow/$cleanId/proceed-payment',
        '/api/v1/mobile/escrow/proceed-payment/$cleanId',
        '/api/v1/escrow/mobile/proceed-payment/$cleanId',
        '/escrow/mobile/$cleanId/proceed-payment',
        '/mobile/escrow/$cleanId/proceed-payment',
      ];
      final response = await _postMultiPaths<PaymentConfirmationData>(
        paths,
        body: request.toJson(),
        fromJson: (json) => PaymentConfirmationData.fromJson(
          json is Map<String, dynamic> ? json : {},
        ),
      );

      if (response.success) {
        // Refresh dashboard on successful payment
        await getEscrowDashboard();
      }
      return response;
    } catch (e) {
      return ApiResponse<PaymentConfirmationData>.error('Payment processing failed: $e');
    }
  }

  /// 5. Share Lock Status (Screens 5 & 11)
  /// GET /api/v1/mobile/escrow/{escrowId}/share-lock-status
  /// GET /api/v1/escrow/mobile/share-lock/{escrowId}
  /// GET /api/v1/mobile/escrow/share-lock/{escrowId}
  /// GET /api/v1/escrow/mobile/{escrowId}/share-lock-status
  Future<ApiResponse<ShareLockStatusData>> getShareLockStatus(String escrowId) async {
    try {
      final cleanId = Uri.encodeComponent(escrowId.trim());
      final paths = [
        '/api/v1/mobile/escrow/$cleanId/share-lock-status',
        '/api/v1/escrow/mobile/share-lock/$cleanId',
        '/api/v1/mobile/escrow/share-lock/$cleanId',
        ApiConfig.mobileEscrowShareLockStatus(cleanId),
        '/escrow/mobile/$cleanId/share-lock-status',
        '/mobile/escrow/$cleanId/share-lock-status',
      ];
      return await _getMultiPaths<ShareLockStatusData>(
        paths,
        fromJson: (json) => ShareLockStatusData.fromJson(
          json is Map<String, dynamic> ? json : {},
        ),
      );
    } catch (e) {
      return ApiResponse<ShareLockStatusData>.error('Failed to load share lock status: $e');
    }
  }

  /// 6. Share Transfer Details (Screens 6 & 12)
  /// GET /api/v1/escrow/mobile/{escrowId}/share-transfer-details
  /// GET /api/v1/escrow/mobile/share-transfer/{escrowId}
  /// GET /api/v1/mobile/escrow/share-transfer/{escrowId}
  /// GET /api/v1/mobile/escrow/{escrowId}/share-transfer-details
  Future<ApiResponse<ShareTransferDetailsData>> getShareTransferDetails(String escrowId) async {
    try {
      final cleanId = Uri.encodeComponent(escrowId.trim());
      final paths = [
        ApiConfig.mobileEscrowShareTransferDetails(cleanId),
        '/api/v1/escrow/mobile/share-transfer/$cleanId',
        '/api/v1/mobile/escrow/share-transfer/$cleanId',
        '/api/v1/mobile/escrow/$cleanId/share-transfer-details',
        '/escrow/mobile/$cleanId/share-transfer-details',
        '/mobile/escrow/$cleanId/share-transfer-details',
      ];
      return await _getMultiPaths<ShareTransferDetailsData>(
        paths,
        fromJson: (json) => ShareTransferDetailsData.fromJson(
          json is Map<String, dynamic> ? json : {},
        ),
      );
    } catch (e) {
      return ApiResponse<ShareTransferDetailsData>.error('Failed to load share transfer details: $e');
    }
  }

  /// 7. Transfer Status Lifecycle (Screens 6 & 12)
  /// GET /api/v1/mobile/escrow/transfer-status/{escrowId}
  /// GET /api/v1/escrow/mobile/transfer-status/{escrowId}
  /// GET /api/v1/escrow/mobile/{escrowId}/transfer-status
  /// GET /api/v1/mobile/escrow/{escrowId}/transfer-status
  Future<ApiResponse<TransferStatusData>> getTransferStatus(String escrowId) async {
    try {
      final cleanId = Uri.encodeComponent(escrowId.trim());
      final paths = [
        '/api/v1/mobile/escrow/transfer-status/$cleanId',
        '/api/v1/escrow/mobile/transfer-status/$cleanId',
        ApiConfig.mobileEscrowTransferStatus(cleanId),
        '/api/v1/mobile/escrow/$cleanId/transfer-status',
        '/escrow/mobile/$cleanId/transfer-status',
        '/mobile/escrow/$cleanId/transfer-status',
      ];
      return await _getMultiPaths<TransferStatusData>(
        paths,
        fromJson: (json) => TransferStatusData.fromJson(
          json is Map<String, dynamic> ? json : {},
        ),
      );
    } catch (e) {
      return ApiResponse<TransferStatusData>.error('Failed to load transfer status: $e');
    }
  }

  /// 8. Settlement Screen & Settlement Completed (Screens 7 & 8)
  /// GET /api/v1/escrow/mobile/{escrowId}/settlement-screen
  /// GET /api/v1/mobile/escrow/{escrowId}/settlement-screen
  /// GET /api/v1/escrow/mobile/{escrowId}/settlement-completed
  /// GET /api/v1/mobile/escrow/{escrowId}/settlement-completed
  Future<ApiResponse<SettlementDetailsData>> getSettlementDetails(String escrowId) async {
    try {
      final cleanId = Uri.encodeComponent(escrowId.trim());
      final paths = [
        ApiConfig.mobileEscrowSettlementScreen(cleanId),
        '/api/v1/mobile/escrow/$cleanId/settlement-screen',
        ApiConfig.mobileEscrowSettlementCompleted(cleanId),
        '/api/v1/mobile/escrow/$cleanId/settlement-completed',
        '/escrow/mobile/$cleanId/settlement-screen',
        '/mobile/escrow/$cleanId/settlement-screen',
      ];
      return await _getMultiPaths<SettlementDetailsData>(
        paths,
        fromJson: (json) => SettlementDetailsData.fromJson(
          json is Map<String, dynamic> ? json : {},
        ),
      );
    } catch (e) {
      return ApiResponse<SettlementDetailsData>.error('Failed to load settlement details: $e');
    }
  }

  /// 9. Escrow Status (Screen 9)
  /// GET /api/v1/escrow/mobile/{escrowId}/status
  /// GET /api/v1/mobile/escrow/status/{escrowId}
  /// GET /api/v1/escrow/mobile/status/{escrowId}
  /// GET /api/v1/mobile/escrow/{escrowId}/status
  Future<ApiResponse<EscrowStatusData>> getEscrowStatus(String escrowId) async {
    try {
      final cleanId = Uri.encodeComponent(escrowId.trim());
      final paths = [
        ApiConfig.mobileEscrowStatus(cleanId),
        '/api/v1/mobile/escrow/status/$cleanId',
        '/api/v1/escrow/mobile/status/$cleanId',
        '/api/v1/mobile/escrow/$cleanId/status',
        '/escrow/mobile/$cleanId/status',
        '/mobile/escrow/$cleanId/status',
      ];
      return await _getMultiPaths<EscrowStatusData>(
        paths,
        fromJson: (json) => EscrowStatusData.fromJson(
          json is Map<String, dynamic> ? json : {},
        ),
      );
    } catch (e) {
      return ApiResponse<EscrowStatusData>.error('Failed to load escrow status: $e');
    }
  }

  /// 10. Escrow Status – View Screen (Screen 10)
  /// GET /api/v1/mobile/escrow/status-view/{escrowId}
  /// GET /api/v1/mobile/escrow/{escrowId}/status-view
  /// GET /api/v1/escrow/mobile/{escrowId}/status-view
  /// GET /api/v1/escrow/mobile/status-view/{escrowId}
  Future<ApiResponse<EscrowStatusViewData>> getEscrowStatusView(String escrowId) async {
    try {
      final cleanId = Uri.encodeComponent(escrowId.trim());
      final paths = [
        '/api/v1/mobile/escrow/status-view/$cleanId',
        '/api/v1/mobile/escrow/$cleanId/status-view',
        ApiConfig.mobileEscrowStatusView(cleanId),
        '/api/v1/escrow/mobile/status-view/$cleanId',
        '/escrow/mobile/$cleanId/status-view',
        '/mobile/escrow/$cleanId/status-view',
      ];
      return await _getMultiPaths<EscrowStatusViewData>(
        paths,
        fromJson: (json) => EscrowStatusViewData.fromJson(
          json is Map<String, dynamic> ? json : {},
        ),
      );
    } catch (e) {
      return ApiResponse<EscrowStatusViewData>.error('Failed to load escrow status view: $e');
    }
  }

  /// 11. Settlement Confirmation (Screen 13)
  /// GET /api/v1/escrow/mobile/settlement/confirmation
  /// GET /api/v1/mobile/escrow/settlement/confirmation
  /// GET /api/v1/mobile/escrow/{escrowId}/settlement-confirmation
  /// GET /api/v1/escrow/mobile/{escrowId}/settlement-confirmation
  Future<ApiResponse<SettlementDetailsData>> getSettlementConfirmation(
    String escrowId, {
    String? settlementId,
  }) async {
    try {
      final cleanId = Uri.encodeComponent(escrowId.trim());
      final paths = [
        ApiConfig.mobileEscrowSettlementConfirmation(cleanId),
        '/api/v1/mobile/escrow/$cleanId/settlement-confirmation',
        '/api/v1/escrow/mobile/settlement/confirmation',
        '/api/v1/mobile/escrow/settlement/confirmation',
        if (settlementId != null && settlementId.isNotEmpty)
          ApiConfig.mobileEscrowSettlementConfirmationById(settlementId),
        '/escrow/mobile/$cleanId/settlement-confirmation',
        '/mobile/escrow/$cleanId/settlement-confirmation',
      ];
      return await _getMultiPaths<SettlementDetailsData>(
        paths,
        queryParams: settlementId != null && settlementId.isNotEmpty
            ? {'settlementId': settlementId}
            : null,
        fromJson: (json) => SettlementDetailsData.fromJson(
          json is Map<String, dynamic> ? json : {},
        ),
      );
    } catch (e) {
      return ApiResponse<SettlementDetailsData>.error('Failed to load settlement confirmation: $e');
    }
  }
}
