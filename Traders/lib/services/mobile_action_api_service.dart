import 'package:flutter/foundation.dart';
import '../core/api_config.dart';
import '../models/api_response_model.dart';
import '../models/mobile_action_models.dart';
import 'api_client.dart';

class MobileActionApiService {
  static final MobileActionApiService instance = MobileActionApiService._internal();
  final ApiClient _client = ApiClient.instance;

  MobileActionApiService._internal();

  static const List<String> _actionsEndpoints = [
    ApiConfig.mobileActions, // '/api/v1/actions/mobile'
    '/actions/mobile',
    '/api/v1/mobile/actions',
    '/mobile/actions',
  ];

  /// Fetches real mobile pending actions from dedicated endpoint GET /api/v1/actions/mobile
  Future<ApiResponse<MobileActionsPageData>> getMobileActions() async {
    ApiResponse<MobileActionsPageData>? lastResponse;

    for (final endpoint in _actionsEndpoints) {
      try {
        final response = await _client.get<MobileActionsPageData>(
          endpoint,
          requiresAuth: true,
          fromJson: (json) {
            if (json is Map<String, dynamic>) {
              return MobileActionsPageData.fromJson(json);
            }
            if (json is List) {
              final list = <MobileActionItemModel>[];
              for (final it in json) {
                if (it is Map<String, dynamic>) {
                  list.add(MobileActionItemModel.fromJson(it));
                }
              }
              return MobileActionsPageData(
                totalCount: list.length,
                bannerText: list.isNotEmpty
                    ? 'You have ${list.length} pending action(s) requiring your attention.'
                    : 'Your account is in good standing. No pending actions require your immediate attention.',
                bannerType: list.any((a) =>
                        a.urgency.toUpperCase() == 'HIGH' ||
                        a.urgencyColor.toUpperCase() == 'RED' ||
                        a.urgency.toUpperCase() == 'CRITICAL' ||
                        a.urgency.toUpperCase() == 'URGENT')
                    ? 'WARNING'
                    : (list.isNotEmpty ? 'INFO' : 'SUCCESS'),
                actions: list,
              );
            }
            return MobileActionsPageData.empty();
          },
        );

        if (response.success && response.data != null) {
          return response;
        }
        lastResponse = response;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[MobileActionApiService] Error on $endpoint: $e');
        }
      }
    }

    return lastResponse ??
        ApiResponse<MobileActionsPageData>.success(
          MobileActionsPageData.empty(),
        );
  }
}
