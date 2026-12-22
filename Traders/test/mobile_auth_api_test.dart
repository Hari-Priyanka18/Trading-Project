import 'package:flutter_test/flutter_test.dart';
import 'package:traders/core/api_config.dart';
import 'package:traders/models/api_response_model.dart';
import 'package:traders/models/mobile_auth_models.dart';
import 'package:traders/core/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Mobile Authentication API Model & Endpoint Tests', () {
    test('ApiConfig has all Swagger endpoints defined correctly', () {
      // Mobile Endpoints
      expect(ApiConfig.mobileProfile, equals('/api/v1/auth/mobile/profile'));
      expect(ApiConfig.registerIndividual, equals('/api/v1/auth/mobile/register/individual'));
      expect(ApiConfig.registerCorporate, equals('/api/v1/auth/mobile/register/corporate'));
      expect(ApiConfig.refreshToken, equals('/api/v1/auth/mobile/refresh-token'));
      expect(ApiConfig.mobileLogin, equals('/api/v1/auth/mobile/login'));
      expect(ApiConfig.forgotPasswordMobile, equals('/api/v1/auth/mobile/forgot-password'));
      expect(ApiConfig.sendOtp, equals('/api/v1/auth/mobile/otp/send'));
      expect(ApiConfig.verifyOtp, equals('/api/v1/auth/mobile/otp/verify'));
      expect(ApiConfig.biometricStatus, equals('/api/v1/auth/mobile/biometric/status'));
      expect(ApiConfig.biometricEnroll, equals('/api/v1/auth/mobile/biometric/enroll'));
      expect(ApiConfig.biometricInitiate, equals('/api/v1/auth/mobile/biometric/initiate'));
      expect(ApiConfig.biometricVerify, equals('/api/v1/auth/mobile/biometric/verify'));
      expect(ApiConfig.biometricDeactivate, equals('/api/v1/auth/mobile/biometric/deactivate'));

      // Core Swagger UI Endpoints
      expect(ApiConfig.authMe, equals('/api/v1/auth/me'));
      expect(ApiConfig.resetPassword, equals('/api/v1/auth/reset-password'));
      expect(ApiConfig.coreRegisterIndividual, equals('/api/v1/auth/register/individual'));
      expect(ApiConfig.coreRegisterCorporate, equals('/api/v1/auth/register/corporate'));
      expect(ApiConfig.coreRefreshToken, equals('/api/v1/auth/refresh-token'));
      expect(ApiConfig.coreLogin, equals('/api/v1/auth/login'));
      expect(ApiConfig.coreKyc, equals('/api/v1/auth/kyc'));
      expect(ApiConfig.coreForgotPasswordMobile, equals('/api/v1/auth/forgot-password/mobile'));
      expect(ApiConfig.coreForgotPasswordEmail, equals('/api/v1/auth/forgot-password/email'));
      expect(ApiConfig.coreDocuments, equals('/api/v1/auth/documents'));
      expect(ApiConfig.coreBankDetails, equals('/api/v1/auth/bank-details'));
    });

    test('MobileAuthResponse JSON parsing', () {
      final json = {
        'accessToken': 'jwt_access_token_123',
        'refreshToken': 'jwt_refresh_token_456',
        'tokenType': 'Bearer',
        'expiresInSeconds': 86400,
        'user': {
          'userId': 101,
          'accountType': 'INDIVIDUAL',
          'displayName': 'Siva Sai Ram',
          'mobileNumber': '9876543210',
          'email': 'sairam@example.com',
          'status': 'ACTIVE',
          'kycCompleted': true,
          'bankAdded': true,
        }
      };

      final response = MobileAuthResponse.fromJson(json);
      expect(response.accessToken, equals('jwt_access_token_123'));
      expect(response.refreshToken, equals('jwt_refresh_token_456'));
      expect(response.user?.userId, equals(101));
      expect(response.user?.displayName, equals('Siva Sai Ram'));
      expect(response.user?.kycCompleted, isTrue);
    });

    test('MobileProfileDto JSON parsing', () {
      final json = {
        'userId': 101,
        'accountType': 'INDIVIDUAL',
        'displayName': 'Siva Sai Ram',
        'email': 'sairam@example.com',
        'mobileNumber': '9876543210',
        'status': 'ACTIVE',
        'referralCode': 'REF12345',
        'kycCompleted': true,
        'panNumber': 'ABCDE1234F',
        'maskedAadhaarNumber': '•••• •••• 1234',
        'bankAdded': true,
        'bankName': 'HDFC Bank',
        'maskedAccountNumber': '•••• •••• 5678',
      };

      final profile = MobileProfileDto.fromJson(json);
      expect(profile.userId, equals(101));
      expect(profile.displayName, equals('Siva Sai Ram'));
      expect(profile.panNumber, equals('ABCDE1234F'));
      expect(profile.maskedAadhaarNumber, equals('•••• •••• 1234'));
      expect(profile.bankName, equals('HDFC Bank'));
    });

    test('IndividualRegisterRequest JSON serialization', () {
      const req = IndividualRegisterRequest(
        fullName: 'Siva Sai Ram',
        email: 'sairam@example.com',
        mobileNumber: '9876543210',
        password: 'Password@123',
        referralCode: 'REF12345',
      );

      final json = req.toJson();
      expect(json['fullName'], equals('Siva Sai Ram'));
      expect(json['email'], equals('sairam@example.com'));
      expect(json['mobileNumber'], equals('9876543210'));
      expect(json['password'], equals('Password@123'));
      expect(json['referralCode'], equals('REF12345'));
    });

    test('CorporateRegisterRequest JSON serialization', () {
      const req = CorporateRegisterRequest(
        companyName: 'Atirath Technologies Pvt Ltd',
        registrationId: 'U72200TG2020PTC123456',
        contactPersonName: 'Rajesh Sharma',
        email: 'corporate@atirathgroup.com',
        mobileNumber: '9811122233',
        password: 'Corporate@123',
      );

      final json = req.toJson();
      expect(json['companyName'], equals('Atirath Technologies Pvt Ltd'));
      expect(json['registrationId'], equals('U72200TG2020PTC123456'));
      expect(json['contactPersonName'], equals('Rajesh Sharma'));
      expect(json['email'], equals('corporate@atirathgroup.com'));
    });

    test('ForgotPasswordMobileRequest JSON serialization', () {
      const req = ForgotPasswordMobileRequest(
        mobileNumber: '9876543210',
        newPassword: 'NewPassword@123',
        confirmPassword: 'NewPassword@123',
      );

      final json = req.toJson();
      expect(json['mobileNumber'], equals('9876543210'));
      expect(json['newPassword'], equals('NewPassword@123'));
      expect(json['confirmPassword'], equals('NewPassword@123'));
    });

    test('ApiResponse parses generic success and error envelopes correctly', () {
      final successJson = {
        'success': true,
        'message': 'Login successful',
        'data': {'userId': 1, 'accountType': 'INDIVIDUAL', 'displayName': 'Test', 'mobileNumber': '9876543210', 'email': 'test@example.com', 'status': 'ACTIVE', 'kycCompleted': false, 'bankAdded': false},
        'errors': null,
        'timestamp': '2026-10-09T12:00:00',
      };

      final apiResp = ApiResponse<MobileUserDto>.fromJson(
        successJson,
        (d) => MobileUserDto.fromJson(d as Map<String, dynamic>),
      );
      expect(apiResp.success, isTrue);
      expect(apiResp.message, equals('Login successful'));
      expect(apiResp.data?.displayName, equals('Test'));

      final errorJson = {
        'success': false,
        'message': 'Invalid credentials',
        'data': null,
        'errors': null,
        'timestamp': '2026-10-09T12:00:00',
      };

      final errResp = ApiResponse<MobileUserDto>.fromJson(errorJson, null);
      expect(errResp.success, isFalse);
      expect(errResp.errorMessage, equals('Invalid credentials'));
    });

    test('UserModel converts to and from profile DTO seamlessly', () {
      const profile = MobileProfileDto(
        userId: 202,
        displayName: 'Siva Sai Ram',
        email: 'sairam@example.com',
        mobileNumber: '9876543210',
        panNumber: 'ABCDE1234F',
        maskedAadhaarNumber: '•••• •••• 9999',
        bankAdded: true,
        bankName: 'ICICI Bank',
        maskedAccountNumber: '•••• •••• 1122',
        kycCompleted: true,
      );

      final user = UserModel.fromProfileDto(profile);
      expect(user.userId, equals(202));
      expect(user.fullName, equals('Siva Sai Ram'));
      expect(user.panNumber, equals('ABCDE1234F'));
      expect(user.maskedAadhaarNumber, equals('•••• •••• 9999'));
      expect(user.bankName, equals('ICICI Bank'));
      expect(user.kycCompleted, isTrue);
    });

    test('ApiResponse correctly treats HTTP 200 with message as success', () {
      final springBootJson = {
        'message': 'Password reset successful',
      };
      final resp = ApiResponse<void>.fromJson(springBootJson, null, statusCode: 200);
      expect(resp.success, isTrue);
      expect(resp.message, equals('Password reset successful'));
    });

    test('resetPassword updates in-memory cache and validateCredentials matches new password', () async {
      final res = await AuthService.instance.resetPassword(
        mobileNumber: '9876543210',
        newPassword: 'BrandNewPassword@2026',
        confirmPassword: 'BrandNewPassword@2026',
      );
      expect(res.success, isTrue);

      final user = AuthService.instance.findUser('9876543210', isMobile: true);
      expect(user, isNotNull);
      expect(user!.password, equals('BrandNewPassword@2026'));

      final credError = AuthService.instance.validateCredentials(
        '9876543210',
        'BrandNewPassword@2026',
        isMobile: true,
      );
      expect(credError, isNull);
    });
  });
}
