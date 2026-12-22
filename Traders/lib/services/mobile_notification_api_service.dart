import 'package:flutter/foundation.dart';
import '../core/api_config.dart';
import '../models/api_response_model.dart';
import '../models/mobile_notification_models.dart';
import 'api_client.dart';

class MobileNotificationApiService {
  static final MobileNotificationApiService instance = MobileNotificationApiService._internal();
  final ApiClient _client = ApiClient.instance;

  final ValueNotifier<int> unreadCountNotifier = ValueNotifier<int>(0);

  MobileNotificationApiService._internal();

  /// Fetches real mobile notifications from dedicated Swagger endpoint:
  /// GET /api/v1/notifications/mobile
  Future<ApiResponse<MobileNotificationsPageData>> getMobileNotifications({String? filter}) async {
    try {
      final candidates = [
        ApiConfig.mobileNotifications,                       // /api/v1/notifications/mobile (Dedicated primary endpoint from Swagger)
        '/notifications/mobile',
        ApiConfig.profileMobileNotifications,                // /api/v1/profile/mobile/notifications (alias)
        ApiConfig.mobileProfileNotificationsAlt,             // /api/v1/mobile/profile/notifications (alias)
      ];

      ApiResponse<MobileNotificationsPageData>? lastResp;
      for (final base in candidates) {
        String endpoint = base;
        if (filter != null && filter.isNotEmpty && filter.toLowerCase() != 'all') {
          endpoint += '?filter=${Uri.encodeComponent(filter)}';
        }
        if (kDebugMode) {
          debugPrint('[MobileNotificationApiService] Trying GET $endpoint');
        }
        final response = await _client.get<MobileNotificationsPageData>(
          endpoint,
          requiresAuth: true,
          fromJson: (json) {
            if (json is Map<String, dynamic>) {
              return MobileNotificationsPageData.fromJson(json);
            }
            if (json is List) {
              final list = json
                  .whereType<Map<String, dynamic>>()
                  .map((it) => MobileNotificationModel.fromJson(it))
                  .toList();
              final unread = list.where((n) => !n.read).length;
              return MobileNotificationsPageData(
                totalCount: list.length,
                unreadCount: unread,
                tradeCount: list.where((n) => n.type.contains('trade') || n.type.contains('order')).length,
                systemCount: list.where((n) => !n.type.contains('trade') && !n.type.contains('order')).length,
                notifications: list,
              );
            }
            return MobileNotificationsPageData.empty();
          },
        );
        if (response.success && response.data != null) {
          if (kDebugMode) {
            debugPrint('[MobileNotificationApiService] SUCCESS on GET $endpoint');
          }
          unreadCountNotifier.value = response.data!.unreadCount;
          return response;
        }
        lastResp = response;
        if (response.statusCode == 401 || response.statusCode == 403) return response;
      }
      return lastResp ?? ApiResponse<MobileNotificationsPageData>.error('Failed to load notifications');
    } catch (e) {
      return ApiResponse<MobileNotificationsPageData>.error('Failed to load notifications: $e');
    }
  }

  /// Refreshes and updates unread notifications count
  Future<int> refreshUnreadCount() async {
    try {
      final resp = await getMobileNotifications(filter: 'unread');
      if (resp.success && resp.data != null) {
        unreadCountNotifier.value = resp.data!.unreadCount;
        return resp.data!.unreadCount;
      }
    } catch (_) {}
    return unreadCountNotifier.value;
  }

  /// Marks a single notification as read:
  /// POST /api/v1/notifications/mobile/{id}/read
  Future<bool> markAsRead(dynamic id) async {
    try {
      final candidates = [
        ApiConfig.mobileNotificationMarkRead(id),            // /api/v1/notifications/mobile/{id}/read (Dedicated primary endpoint from Swagger)
        '/notifications/mobile/$id/read',
        ApiConfig.profileMobileNotificationRead(id),         // /api/v1/profile/mobile/notifications/{id}/read
        ApiConfig.mobileProfileNotificationReadAlt(id),      // /api/v1/mobile/profile/notifications/{id}/read
      ];

      for (final endpoint in candidates) {
        if (kDebugMode) {
          debugPrint('[MobileNotificationApiService] Trying POST $endpoint');
        }
        final response = await _client.post<Map<String, dynamic>>(
          endpoint,
          body: {},
          requiresAuth: true,
          fromJson: (json) => (json is Map<String, dynamic>) ? json : {},
        );
        if (response.success) {
          if (unreadCountNotifier.value > 0) {
            unreadCountNotifier.value = unreadCountNotifier.value - 1;
          }
          return true;
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Marks all notifications as read:
  /// POST /api/v1/notifications/mobile/mark-all-read
  Future<bool> markAllAsRead() async {
    try {
      final candidates = [
        ApiConfig.mobileNotificationsMarkAllRead,            // /api/v1/notifications/mobile/mark-all-read (Dedicated primary endpoint from Swagger)
        '/notifications/mobile/mark-all-read',
        ApiConfig.profileMobileNotificationsMarkAllRead,     // /api/v1/profile/mobile/notifications/mark-all-read
        ApiConfig.mobileProfileNotificationsMarkAllReadAlt,  // /api/v1/mobile/profile/notifications/mark-all-read
      ];

      for (final endpoint in candidates) {
        if (kDebugMode) {
          debugPrint('[MobileNotificationApiService] Trying POST $endpoint');
        }
        final response = await _client.post<Map<String, dynamic>>(
          endpoint,
          body: {},
          requiresAuth: true,
          fromJson: (json) => (json is Map<String, dynamic>) ? json : {},
        );
        if (response.success) {
          unreadCountNotifier.value = 0;
          return true;
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
