import '../core/api_config.dart';
import '../models/api_response_model.dart';
import '../models/mobile_dashboard_models.dart';
import 'api_client.dart';

class MobileDashboardApiService {
  static final MobileDashboardApiService instance = MobileDashboardApiService._internal();
  final ApiClient _client = ApiClient.instance;

  MobileDashboardApiService._internal();

  /// Fetches real mobile dashboard data from dedicated endpoint GET /api/v1/dashboard/mobile
  Future<ApiResponse<MobileDashboardData>> getMobileDashboard() async {
    try {
      final response = await _client.get<MobileDashboardData>(
        ApiConfig.mobileDashboard,
        requiresAuth: true,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileDashboardData.fromJson(json);
          }
          return MobileDashboardData.fallback();
        },
      );
      return response;
    } catch (e) {
      return ApiResponse<MobileDashboardData>.error('Failed to load dashboard data: $e');
    }
  }
}
