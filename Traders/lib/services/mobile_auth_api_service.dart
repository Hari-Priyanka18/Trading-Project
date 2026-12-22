import '../core/api_config.dart';
import '../models/api_response_model.dart';
import '../models/mobile_auth_models.dart';
import 'api_client.dart';

class MobileAuthApiService {
  static final MobileAuthApiService instance = MobileAuthApiService._internal();
  final ApiClient _client = ApiClient.instance;

  MobileAuthApiService._internal();

  /// 1. GET /api/v1/auth/mobile/profile
  /// Returns lightweight, compact profile data tailored for mobile screen widgets
  Future<ApiResponse<MobileProfileDto>> getProfile() async {
    return _client.get<MobileProfileDto>(
      ApiConfig.mobileProfile,
      requiresAuth: true,
      fromJson: (json) => MobileProfileDto.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 2. POST /api/v1/auth/mobile/register/individual
  /// Creates Individual account and returns lightweight Mobile Auth payload with tokens
  Future<ApiResponse<MobileAuthResponse>> registerIndividual(
    IndividualRegisterRequest request,
  ) async {
    final response = await _client.post<MobileAuthResponse>(
      ApiConfig.registerIndividual,
      body: request.toJson(),
      requiresAuth: false,
      fromJson: (json) => MobileAuthResponse.fromJson(json as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      await _client.saveTokens(
        accessToken: response.data!.accessToken,
        refreshToken: response.data!.refreshToken,
      );
    }

    return response;
  }

  /// 3. POST /api/v1/auth/mobile/register/corporate
  /// Creates Corporate account and returns lightweight Mobile Auth payload with tokens
  Future<ApiResponse<MobileAuthResponse>> registerCorporate(
    CorporateRegisterRequest request,
  ) async {
    final response = await _client.post<MobileAuthResponse>(
      ApiConfig.registerCorporate,
      body: request.toJson(),
      requiresAuth: false,
      fromJson: (json) => MobileAuthResponse.fromJson(json as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      await _client.saveTokens(
        accessToken: response.data!.accessToken,
        refreshToken: response.data!.refreshToken,
      );
    }

    return response;
  }

  /// 4. POST /api/v1/auth/mobile/login
  /// Mobile login with Phone/Email + Password, returning compact payload and tokens
  Future<ApiResponse<MobileAuthResponse>> login(
    LoginRequest request,
  ) async {
    final response = await _client.post<MobileAuthResponse>(
      ApiConfig.mobileLogin,
      body: request.toJson(),
      requiresAuth: false,
      fromJson: (json) => MobileAuthResponse.fromJson(json as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      await _client.saveTokens(
        accessToken: response.data!.accessToken,
        refreshToken: response.data!.refreshToken,
      );
    }

    return response;
  }

  /// 5. POST /api/v1/auth/mobile/refresh-token
  /// Refreshes mobile access & refresh tokens
  Future<ApiResponse<MobileAuthResponse>> refreshToken({
    String? token,
  }) async {
    final tokenToUse = token ?? _client.refreshToken;
    if (tokenToUse == null || tokenToUse.isEmpty) {
      return ApiResponse.error('No refresh token available');
    }

    final response = await _client.post<MobileAuthResponse>(
      ApiConfig.refreshToken,
      body: RefreshTokenRequest(refreshToken: tokenToUse).toJson(),
      requiresAuth: false,
      fromJson: (json) => MobileAuthResponse.fromJson(json as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      await _client.saveTokens(
        accessToken: response.data!.accessToken,
        refreshToken: response.data!.refreshToken,
      );
    }

    return response;
  }

  /// 6. POST /api/v1/auth/mobile/forgot-password
  /// Updates password for mobile number after OTP verification
  Future<ApiResponse<void>> forgotPassword(
    ForgotPasswordMobileRequest request,
  ) async {
    return _client.post<void>(
      ApiConfig.forgotPasswordMobile,
      body: request.toJson(),
      requiresAuth: false,
    );
  }

  /// 7. POST /api/v1/auth/mobile/otp/send
  /// Generates and sends OTP to mobile number or email via backend gateway
  Future<ApiResponse<OtpResponse>> sendOtp(
    OtpSendRequest request,
  ) async {
    return _client.post<OtpResponse>(
      ApiConfig.sendOtp,
      body: request.toJson(),
      requiresAuth: false,
      fromJson: (json) => OtpResponse.fromJson(json),
    );
  }

  /// 8. POST /api/v1/auth/mobile/otp/verify
  /// Verifies 6-digit OTP code against backend
  Future<ApiResponse<bool>> verifyOtp(
    OtpVerifyRequest request,
  ) async {
    return _client.post<bool>(
      ApiConfig.verifyOtp,
      body: request.toJson(),
      requiresAuth: false,
      fromJson: (json) {
        if (json is bool) return json;
        if (json == null) return true;
        if (json is Map) {
          return json['verified'] == true || json['success'] == true || json['valid'] == true;
        }
        return true;
      },
    );
  }

  // =========================================================================
  // DEDICATED MOBILE BIOMETRIC ENDPOINTS (Swagger Mobile UI)
  // =========================================================================

  /// 9. GET /api/v1/auth/mobile/biometric/status
  /// Retrieves device biometric enrollment status for current user
  Future<ApiResponse<BiometricStatusResponse>> getBiometricStatus() async {
    return _client.get<BiometricStatusResponse>(
      ApiConfig.biometricStatus,
      requiresAuth: true,
      fromJson: (json) => BiometricStatusResponse.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 10. POST /api/v1/auth/mobile/biometric/enroll
  /// Registers device biometric public key & credentials with backend
  Future<ApiResponse<bool>> enrollBiometric(
    BiometricEnrollRequest request,
  ) async {
    return _client.post<bool>(
      ApiConfig.biometricEnroll,
      body: request.toJson(),
      requiresAuth: true,
      fromJson: (json) => json == true || (json is Map && json['success'] == true),
    );
  }

  /// 11. POST /api/v1/auth/mobile/biometric/initiate
  /// Requests a server cryptographic nonce/challenge for biometric signature verification
  Future<ApiResponse<BiometricInitiateResponse>> initiateBiometric(
    BiometricInitiateRequest request,
  ) async {
    return _client.post<BiometricInitiateResponse>(
      ApiConfig.biometricInitiate,
      body: request.toJson(),
      requiresAuth: false,
      fromJson: (json) => BiometricInitiateResponse.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 12. POST /api/v1/auth/mobile/biometric/verify
  /// Verifies device biometric challenge signature and issues mobile JWT tokens
  Future<ApiResponse<MobileAuthResponse>> verifyBiometric(
    BiometricVerifyRequest request,
  ) async {
    final response = await _client.post<MobileAuthResponse>(
      ApiConfig.biometricVerify,
      body: request.toJson(),
      requiresAuth: false,
      fromJson: (json) => MobileAuthResponse.fromJson(json as Map<String, dynamic>),
    );

    if (response.success && response.data != null) {
      await _client.saveTokens(
        accessToken: response.data!.accessToken,
        refreshToken: response.data!.refreshToken,
      );
    }

    return response;
  }

  /// 13. DELETE /api/v1/auth/mobile/biometric/deactivate
  /// Revokes biometric enrollment for this device on the server
  Future<ApiResponse<bool>> deactivateBiometric(
    BiometricDeactivateRequest request,
  ) async {
    return _client.delete<bool>(
      ApiConfig.biometricDeactivate,
      body: request.toJson(),
      requiresAuth: true,
      fromJson: (json) => json == true || (json is Map && json['success'] == true),
    );
  }

  /// Helper: Authenticates with biometrics (via token refresh or biometric verify)
  Future<ApiResponse<MobileAuthResponse>> loginWithBiometric({
    String? refreshToken,
  }) async {
    return this.refreshToken(token: refreshToken);
  }

  // =========================================================================
  // CORE AUTHENTICATION & ACCOUNT MANAGEMENT ENDPOINTS (Swagger UI)
  // =========================================================================

  /// GET /api/v1/auth/me
  /// Returns authenticated user profile from core auth service
  Future<ApiResponse<MobileProfileDto>> getAuthMe() async {
    return _client.get<MobileProfileDto>(
      ApiConfig.authMe,
      requiresAuth: true,
      fromJson: (json) => MobileProfileDto.fromJson(json as Map<String, dynamic>),
    );
  }

  /// POST /api/v1/auth/reset-password
  /// Resets user password using email verification token
  Future<ApiResponse<void>> resetPasswordWithToken(
    ResetPasswordEmailTokenRequest request,
  ) async {
    return _client.post<void>(
      ApiConfig.resetPassword,
      body: request.toJson(),
      requiresAuth: false,
    );
  }

  /// POST /api/v1/auth/forgot-password/email
  /// Triggers forgot password reset link/OTP to user's registered email
  Future<ApiResponse<void>> forgotPasswordEmail(
    ForgotPasswordEmailRequest request,
  ) async {
    return _client.post<void>(
      ApiConfig.coreForgotPasswordEmail,
      body: request.toJson(),
      requiresAuth: false,
    );
  }

  /// POST /api/v1/auth/forgot-password/mobile
  /// Triggers password reset for mobile number
  Future<ApiResponse<void>> forgotPasswordMobileCore(
    ForgotPasswordMobileRequest request,
  ) async {
    return _client.post<void>(
      ApiConfig.coreForgotPasswordMobile,
      body: request.toJson(),
      requiresAuth: false,
    );
  }

  /// POST /api/v1/auth/kyc
  /// Submits Identity / KYC details (PAN, Aadhaar, Address, Occupation)
  Future<ApiResponse<bool>> submitKyc(
    KycSubmitRequest request,
  ) async {
    return _client.post<bool>(
      ApiConfig.coreKyc,
      body: request.toJson(),
      requiresAuth: true,
      fromJson: (json) => json == true || (json is Map && json['success'] == true),
    );
  }

  /// POST /api/v1/auth/documents
  /// Uploads & registers an account document (PAN, Aadhaar, Cheque, Address Proof)
  Future<ApiResponse<bool>> uploadDocument(
    DocumentUploadRequest request,
  ) async {
    return _client.post<bool>(
      ApiConfig.coreDocuments,
      body: request.toJson(),
      requiresAuth: true,
      fromJson: (json) => json == true || (json is Map && json['success'] == true),
    );
  }

  /// POST /api/v1/auth/bank-details
  /// Submits user bank account details for verification & trading settlements
  Future<ApiResponse<bool>> submitBankDetails(
    BankDetailsRequest request,
  ) async {
    return _client.post<bool>(
      ApiConfig.coreBankDetails,
      body: request.toJson(),
      requiresAuth: true,
      fromJson: (json) => json == true || (json is Map && json['success'] == true),
    );
  }
}


