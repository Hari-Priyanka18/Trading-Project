import 'package:flutter/foundation.dart';
import '../core/api_config.dart';
import '../core/auth_service.dart';
import '../models/api_response_model.dart';
import '../models/mobile_profile_models.dart';
import 'api_client.dart';

class MobileProfileApiService {
  static final MobileProfileApiService instance = MobileProfileApiService._internal();
  final ApiClient _client = ApiClient.instance;

  final ValueNotifier<MobileProfileOverviewData?> profileNotifier =
      ValueNotifier<MobileProfileOverviewData?>(null);
  final ValueNotifier<MobileKycData?> kycNotifier =
      ValueNotifier<MobileKycData?>(null);
  final ValueNotifier<MobileSecuritySettings?> securityNotifier =
      ValueNotifier<MobileSecuritySettings?>(null);
  final ValueNotifier<MobileAppSettings?> settingsNotifier =
      ValueNotifier<MobileAppSettings?>(null);
  final ValueNotifier<MobileActiveDevicesPageData?> devicesNotifier =
      ValueNotifier<MobileActiveDevicesPageData?>(null);

  MobileProfileApiService._internal();

  static const List<String> _profileCandidates = [
    ApiConfig.profileMobileOverview,        // /api/v1/profile/mobile/overview
    ApiConfig.mobileProfileOverviewAlt,     // /api/v1/mobile/profile/overview
    ApiConfig.profileMobile,                // /api/v1/profile/mobile
    ApiConfig.mobileProfileAlt,             // /api/v1/mobile/profile
    '/api/v1/profile/mobile/',
    '/api/v1/mobile/profile/',
    '/profile/mobile/overview',
    '/mobile/profile',
  ];

  static const List<String> _kycCandidates = [
    ApiConfig.profileMobileKyc,             // /api/v1/profile/mobile/kyc
    ApiConfig.mobileKycAlt,                 // /api/v1/mobile/profile/kyc
    '/profile/mobile/kyc',
    '/mobile/kyc',
  ];

  static const List<String> _kycSubmitCandidates = [
    ApiConfig.profileMobileKyc,             // /api/v1/profile/mobile/kyc
    ApiConfig.mobileKycAlt,                 // /api/v1/mobile/profile/kyc
    '/profile/mobile/kyc',
    '/mobile/kyc',
  ];

  static const List<String> _bankAccountsCandidates = [
    ApiConfig.profileMobileBankAccounts,    // /api/v1/profile/mobile/bank-accounts
    ApiConfig.mobileProfileBankAccountsAlt, // /api/v1/mobile/profile/bank-accounts
  ];

  static const List<String> _securityCandidates = [
    ApiConfig.profileMobileSecurity,        // /api/v1/profile/mobile/security
    ApiConfig.mobileProfileSecurityAlt,     // /api/v1/mobile/profile/security
  ];

  static const List<String> _devicesCandidates = [
    ApiConfig.profileMobileDevices,         // /api/v1/profile/mobile/devices
    ApiConfig.mobileProfileDevicesAlt,      // /api/v1/mobile/profile/devices
  ];

  static const List<String> _documentsCandidates = [
    ApiConfig.profileMobileDocuments,       // /api/v1/profile/mobile/documents
    ApiConfig.mobileProfileDocumentsAlt,    // /api/v1/mobile/profile/documents
  ];

  static const List<String> _settingsCandidates = [
    ApiConfig.profileMobileSettings,        // /api/v1/profile/mobile/settings
    ApiConfig.mobileProfileSettingsAlt,     // /api/v1/mobile/profile/settings
  ];

  /// Helper to send GET request trying multiple candidate endpoints
  Future<ApiResponse<T>> _getWithCandidates<T>(
    List<String> candidates, {
    T Function(dynamic)? fromJson,
  }) async {
    ApiResponse<T>? lastResp;
    for (final path in candidates) {
      if (kDebugMode) {
        debugPrint('[MobileProfileApiService] Trying GET $path');
      }
      final resp = await _client.get<T>(
        path,
        requiresAuth: true,
        fromJson: fromJson,
      );

      if (resp.success && resp.data != null) {
        if (kDebugMode) {
          debugPrint('[MobileProfileApiService] SUCCESS on GET $path');
        }
        return resp;
      }

      lastResp = resp;

      // 401 or 403 means auth issue, no point trying other path variants
      if (resp.statusCode == 401 || resp.statusCode == 403) {
        return resp;
      }
    }

    return lastResp ?? ApiResponse<T>.error('All candidate endpoints failed');
  }

  /// Helper to send POST request trying multiple candidate endpoints
  Future<ApiResponse<T>> _postWithCandidates<T>(
    List<String> candidates, {
    dynamic body,
    T Function(dynamic)? fromJson,
  }) async {
    ApiResponse<T>? lastResp;
    for (final path in candidates) {
      if (kDebugMode) {
        debugPrint('[MobileProfileApiService] Trying POST $path');
      }
      final resp = await _client.post<T>(
        path,
        body: body,
        requiresAuth: true,
        fromJson: fromJson,
      );

      if (resp.success) {
        if (kDebugMode) {
          debugPrint('[MobileProfileApiService] SUCCESS on POST $path');
        }
        return resp;
      }

      lastResp = resp;

      if (resp.statusCode == 401 || resp.statusCode == 403) {
        return resp;
      }
    }

    return lastResp ?? ApiResponse<T>.error('All candidate endpoints failed');
  }

  /// Helper to send PUT request trying multiple candidate endpoints
  Future<ApiResponse<T>> _putWithCandidates<T>(
    List<String> candidates, {
    dynamic body,
    T Function(dynamic)? fromJson,
  }) async {
    ApiResponse<T>? lastResp;
    for (final path in candidates) {
      if (kDebugMode) {
        debugPrint('[MobileProfileApiService] Trying PUT $path');
      }
      final resp = await _client.put<T>(
        path,
        body: body,
        requiresAuth: true,
        fromJson: fromJson,
      );

      if (resp.success) {
        if (kDebugMode) {
          debugPrint('[MobileProfileApiService] SUCCESS on PUT $path');
        }
        return resp;
      }

      lastResp = resp;

      if (resp.statusCode == 401 || resp.statusCode == 403) {
        return resp;
      }
    }

    return lastResp ?? ApiResponse<T>.error('All candidate endpoints failed');
  }

  /// Helper to send DELETE request trying multiple candidate endpoints
  Future<ApiResponse<T>> _deleteWithCandidates<T>(
    List<String> candidates, {
    dynamic body,
    T Function(dynamic)? fromJson,
  }) async {
    ApiResponse<T>? lastResp;
    for (final path in candidates) {
      if (kDebugMode) {
        debugPrint('[MobileProfileApiService] Trying DELETE $path');
      }
      final resp = await _client.delete<T>(
        path,
        body: body,
        requiresAuth: true,
        fromJson: fromJson,
      );

      if (resp.success) {
        if (kDebugMode) {
          debugPrint('[MobileProfileApiService] SUCCESS on DELETE $path');
        }
        return resp;
      }

      lastResp = resp;

      if (resp.statusCode == 401 || resp.statusCode == 403) {
        return resp;
      }
    }

    return lastResp ?? ApiResponse<T>.error('All candidate endpoints failed');
  }

  /// 8. Profile Overview
  /// Primary Endpoint: /profile/mobile/overview (Alias: /mobile/profile)
  Future<ApiResponse<MobileProfileOverviewData>> getProfileOverview() async {
    try {
      final response = await _getWithCandidates<MobileProfileOverviewData>(
        _profileCandidates,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileProfileOverviewData.fromJson(json);
          }
          throw Exception('Invalid profile overview data');
        },
      );

      if (response.success && response.data != null) {
        final profile = response.data!;
        profileNotifier.value = profile;

        // Sync with AuthService currentUser so entire app has live DB profile
        final current = AuthService.instance.currentUser;
        AuthService.instance.setCurrentUser(
          UserModel(
            userId: profile.userId,
            accountType: profile.accountType,
            fullName: profile.fullName,
            email: profile.email,
            mobileNumber: profile.mobileNumber,
            dateOfBirth: profile.dateOfBirth,
            country: current.country.isNotEmpty ? current.country : 'India',
            panNumber: profile.panNumber,
            maskedAadhaarNumber: profile.maskedAadhaarNumber,
            status: profile.status,
            kycCompleted: profile.kycCompleted,
            bankAdded: profile.bankAdded,
            bankName: profile.bankName,
            maskedAccountNumber: profile.maskedAccountNumber,
            profilePhotoPath: current.profilePhotoPath,
            address: current.address,
            isMobileVerified: true,
            isEmailVerified: true,
          ),
        );
      }
      return response;
    } catch (e) {
      return ApiResponse<MobileProfileOverviewData>.error('Failed to load profile: $e');
    }
  }

  /// 9. KYC Verification - A. Get KYC Details
  /// Primary Endpoint: /profile/mobile/kyc (Alias: /mobile/kyc)
  Future<ApiResponse<MobileKycData>> getKycDetails() async {
    try {
      final response = await _getWithCandidates<MobileKycData>(
        _kycCandidates,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileKycData.fromJson(json);
          }
          throw Exception('Invalid KYC data');
        },
      );

      if (response.success && response.data != null) {
        kycNotifier.value = response.data;
      }
      return response;
    } catch (e) {
      return ApiResponse<MobileKycData>.error('Failed to load KYC details: $e');
    }
  }

  /// 9. KYC Verification - B. Submit / Update KYC Details
  /// Endpoint: /profile/mobile/kyc
  Future<ApiResponse<Map<String, dynamic>>> submitKyc(MobileKycSubmitRequest request) async {
    try {
      final response = await _postWithCandidates<Map<String, dynamic>>(
        _kycSubmitCandidates,
        body: request.toJson(),
        fromJson: (json) => json is Map<String, dynamic> ? json : {},
      );

      if (response.success) {
        // Refresh local KYC data and profile overview from database
        await getKycDetails();
        await getProfileOverview();
      }
      return response;
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>.error('Failed to submit KYC details: $e');
    }
  }

  // =========================================================================
  // Screen 1: Bank & Settlements Screen
  // Endpoints:
  // GET  /api/v1/profile/mobile/bank-accounts, /api/v1/mobile/profile/bank-accounts
  // POST /api/v1/profile/mobile/bank-accounts, /api/v1/mobile/profile/bank-accounts
  // PUT  /api/v1/profile/mobile/bank-accounts/{accountId}/primary, /api/v1/mobile/profile/bank-accounts/{accountId}/primary
  // =========================================================================
  Future<ApiResponse<MobileBankAccountsPageData>> getBankAccountsPage() async {
    try {
      return await _getWithCandidates<MobileBankAccountsPageData>(
        _bankAccountsCandidates,
        fromJson: (json) {
          if (json is Map<String, dynamic> || json is List) {
            return MobileBankAccountsPageData.fromJson(json);
          }
          throw Exception('Invalid bank accounts data');
        },
      );
    } catch (e) {
      return ApiResponse<MobileBankAccountsPageData>.error('Failed to load bank accounts: $e');
    }
  }

  Future<ApiResponse<List<MobileBankAccount>>> getBankAccounts() async {
    final resp = await getBankAccountsPage();
    if (resp.success && resp.data != null) {
      return ApiResponse<List<MobileBankAccount>>(
        success: true,
        message: resp.message,
        data: resp.data!.accounts,
        statusCode: resp.statusCode,
      );
    }
    return ApiResponse<List<MobileBankAccount>>(
      success: false,
      message: resp.message,
      errors: resp.errors,
      statusCode: resp.statusCode,
    );
  }

  Future<ApiResponse<MobileBankAccountsPageData>> addBankAccount(Map<String, dynamic> data) async {
    try {
      final resp = await _postWithCandidates<MobileBankAccountsPageData>(
        _bankAccountsCandidates,
        body: data,
        fromJson: (json) => MobileBankAccountsPageData.fromJson(json),
      );
      if (resp.success) {
        await getProfileOverview();
      }
      return resp;
    } catch (e) {
      return ApiResponse<MobileBankAccountsPageData>.error('Failed to add bank account: $e');
    }
  }

  Future<ApiResponse<MobileBankAccountsPageData>> setPrimaryBankAccount(dynamic accountId) async {
    try {
      final candidates = [
        ApiConfig.profileMobileBankAccountPrimary(accountId),
        ApiConfig.mobileProfileBankAccountPrimaryAlt(accountId),
      ];
      final resp = await _putWithCandidates<MobileBankAccountsPageData>(
        candidates,
        fromJson: (json) => MobileBankAccountsPageData.fromJson(json),
      );
      if (resp.success) {
        await getProfileOverview();
      }
      return resp;
    } catch (e) {
      return ApiResponse<MobileBankAccountsPageData>.error('Failed to set primary bank account: $e');
    }
  }

  // =========================================================================
  // Screen 2: Security Screen
  // Endpoints:
  // GET  /api/v1/profile/mobile/security, /api/v1/mobile/profile/security
  // POST /api/v1/profile/mobile/security/sign-out-all, /api/v1/mobile/profile/security/sign-out-all
  // PUT  /api/v1/profile/mobile/security/login-alerts?enable=..., /api/v1/mobile/profile/security/login-alerts?enable=...
  // PUT  /api/v1/profile/mobile/security/2fa?enable=..., /api/v1/mobile/profile/security/2fa?enable=...
  // =========================================================================
  Future<ApiResponse<MobileSecuritySettings>> getSecuritySettings() async {
    try {
      final resp = await _getWithCandidates<MobileSecuritySettings>(
        _securityCandidates,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileSecuritySettings.fromJson(json);
          }
          throw Exception('Invalid security settings data');
        },
      );
      if (resp.success && resp.data != null) {
        securityNotifier.value = resp.data;
      }
      return resp;
    } catch (e) {
      return ApiResponse<MobileSecuritySettings>.error('Failed to load security settings: $e');
    }
  }

  Future<ApiResponse<MobileSecuritySettings>> toggle2fa(bool enabled) async {
    try {
      final candidates = [
        '${ApiConfig.profileMobileSecurity2fa}?enable=$enabled',
        '${ApiConfig.mobileProfileSecurity2faAlt}?enable=$enabled',
      ];
      final resp = await _putWithCandidates<MobileSecuritySettings>(
        candidates,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileSecuritySettings.fromJson(json);
          }
          throw Exception('Invalid security settings response');
        },
      );
      if (resp.success && resp.data != null) {
        securityNotifier.value = resp.data;
      }
      return resp;
    } catch (e) {
      return ApiResponse<MobileSecuritySettings>.error('Failed to toggle 2FA: $e');
    }
  }

  Future<ApiResponse<MobileSecuritySettings>> toggleLoginAlerts(bool enabled) async {
    try {
      final candidates = [
        '${ApiConfig.profileMobileSecurityLoginAlerts}?enable=$enabled',
        '${ApiConfig.mobileProfileSecurityLoginAlertsAlt}?enable=$enabled',
      ];
      final resp = await _putWithCandidates<MobileSecuritySettings>(
        candidates,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileSecuritySettings.fromJson(json);
          }
          throw Exception('Invalid security settings response');
        },
      );
      if (resp.success && resp.data != null) {
        securityNotifier.value = resp.data;
      }
      return resp;
    } catch (e) {
      return ApiResponse<MobileSecuritySettings>.error('Failed to toggle login alerts: $e');
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> signOutAllSecurity() async {
    try {
      final candidates = [
        ApiConfig.profileMobileSecuritySignOutAll,
        ApiConfig.mobileProfileSecuritySignOutAllAlt,
      ];
      return await _postWithCandidates<Map<String, dynamic>>(
        candidates,
        body: {},
        fromJson: (json) => json is Map<String, dynamic> ? json : {},
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>.error('Failed to sign out all sessions: $e');
    }
  }

  // =========================================================================
  // Screen 3: Active Devices Screen
  // Endpoints:
  // GET    /api/v1/profile/mobile/devices, /api/v1/mobile/profile/devices
  // DELETE /api/v1/profile/mobile/devices/{deviceId}, /api/v1/mobile/profile/devices/{deviceId}
  // POST   /api/v1/profile/mobile/devices/sign-out-all, /api/v1/mobile/profile/devices/sign-out-all
  // =========================================================================
  Future<ApiResponse<MobileActiveDevicesPageData>> getActiveDevicesPage() async {
    try {
      final resp = await _getWithCandidates<MobileActiveDevicesPageData>(
        _devicesCandidates,
        fromJson: (json) {
          if (json is Map<String, dynamic> || json is List) {
            return MobileActiveDevicesPageData.fromJson(json);
          }
          throw Exception('Invalid active devices data');
        },
      );
      if (resp.success && resp.data != null) {
        devicesNotifier.value = resp.data;
      }
      return resp;
    } catch (e) {
      return ApiResponse<MobileActiveDevicesPageData>.error('Failed to load active devices: $e');
    }
  }

  Future<ApiResponse<List<MobileActiveDevice>>> getActiveDevices() async {
    final resp = await getActiveDevicesPage();
    if (resp.success && resp.data != null) {
      return ApiResponse<List<MobileActiveDevice>>(
        success: true,
        message: resp.message,
        data: resp.data!.devices,
        statusCode: resp.statusCode,
      );
    }
    return ApiResponse<List<MobileActiveDevice>>(
      success: false,
      message: resp.message,
      errors: resp.errors,
      statusCode: resp.statusCode,
    );
  }

  Future<ApiResponse<MobileActiveDevicesPageData>> signOutDevice(dynamic deviceId) async {
    try {
      final candidates = [
        ApiConfig.profileMobileDeviceDelete(deviceId),
        ApiConfig.mobileProfileDeviceDeleteAlt(deviceId),
      ];
      final resp = await _deleteWithCandidates<MobileActiveDevicesPageData>(
        candidates,
        fromJson: (json) => MobileActiveDevicesPageData.fromJson(json),
      );
      if (resp.success && resp.data != null) {
        devicesNotifier.value = resp.data;
      }
      return resp;
    } catch (e) {
      return ApiResponse<MobileActiveDevicesPageData>.error('Failed to sign out device: $e');
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> signOutAllDevices() async {
    try {
      final candidates = [
        ApiConfig.profileMobileDevicesSignOutAll,
        ApiConfig.mobileProfileDevicesSignOutAllAlt,
      ];
      return await _postWithCandidates<Map<String, dynamic>>(
        candidates,
        body: {},
        fromJson: (json) => json is Map<String, dynamic> ? json : {},
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>.error('Failed to sign out all devices: $e');
    }
  }

  // =========================================================================
  // Screen 5: Documents Screen
  // Endpoints:
  // GET /api/v1/profile/mobile/documents, /api/v1/mobile/profile/documents
  // =========================================================================
  Future<ApiResponse<MobileDocumentsPageData>> getDocumentsGrouped() async {
    try {
      return await _getWithCandidates<MobileDocumentsPageData>(
        _documentsCandidates,
        fromJson: (json) {
          if (json is Map<String, dynamic> || json is List) {
            return MobileDocumentsPageData.fromJson(json);
          }
          throw Exception('Invalid documents data');
        },
      );
    } catch (e) {
      return ApiResponse<MobileDocumentsPageData>.error('Failed to load documents: $e');
    }
  }

  Future<ApiResponse<List<MobileDocumentItem>>> getDocuments() async {
    final resp = await getDocumentsGrouped();
    if (resp.success && resp.data != null) {
      final flat = resp.data!.groups.expand((g) => g.documents).toList();
      return ApiResponse<List<MobileDocumentItem>>(
        success: true,
        message: resp.message,
        data: flat,
        statusCode: resp.statusCode,
      );
    }
    return ApiResponse<List<MobileDocumentItem>>(
      success: false,
      message: resp.message,
      errors: resp.errors,
      statusCode: resp.statusCode,
    );
  }

  // =========================================================================
  // Screen 6: App Settings Screen
  // Endpoints:
  // GET /api/v1/profile/mobile/settings, /api/v1/mobile/profile/settings
  // PUT /api/v1/profile/mobile/settings, /api/v1/mobile/profile/settings
  // =========================================================================
  Future<ApiResponse<MobileAppSettings>> getAppSettings() async {
    try {
      final resp = await _getWithCandidates<MobileAppSettings>(
        _settingsCandidates,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileAppSettings.fromJson(json);
          }
          throw Exception('Invalid app settings data');
        },
      );
      if (resp.success && resp.data != null) {
        settingsNotifier.value = resp.data;
      }
      return resp;
    } catch (e) {
      return ApiResponse<MobileAppSettings>.error('Failed to load app settings: $e');
    }
  }

  Future<ApiResponse<MobileAppSettings>> updateAppSettings(Map<String, dynamic> settings) async {
    try {
      final resp = await _putWithCandidates<MobileAppSettings>(
        _settingsCandidates,
        body: settings,
        fromJson: (json) {
          if (json is Map<String, dynamic>) {
            return MobileAppSettings.fromJson(json);
          }
          throw Exception('Invalid app settings response');
        },
      );
      if (resp.success && resp.data != null) {
        settingsNotifier.value = resp.data;
      }
      return resp;
    } catch (e) {
      return ApiResponse<MobileAppSettings>.error('Failed to update app settings: $e');
    }
  }
}
