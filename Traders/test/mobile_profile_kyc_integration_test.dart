import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/models/mobile_profile_models.dart';
import 'package:traders/services/api_client.dart';
import 'package:traders/services/mobile_profile_api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ApiClient.instance.resetHttpClient();
    await ApiClient.instance.saveTokens(
      accessToken: 'test_access_token',
      refreshToken: 'test_refresh_token',
    );
  });

  tearDown(() {
    ApiClient.instance.resetHttpClient();
  });

  group('Module 3: Profile Overview Model & Service Tests', () {
    const profileJsonSample = {
      "success": true,
      "message": "Mobile profile retrieved successfully",
      "data": {
        "userId": 1,
        "memberId": "ATG-M-1001",
        "fullName": "Sairam V",
        "email": "sairam.v@atirathgroup.com",
        "mobileNumber": "9876543210",
        "accountType": "INDIVIDUAL",
        "status": "ACTIVE",
        "memberSince": "15 Oct 2026",
        "avatarInitials": "SV",
        "kycCompleted": true,
        "kycStatus": "VERIFIED",
        "kycBadgeText": "KYC Verified",
        "kycBadgeColor": "green",
        "tradingEligible": true,
        "panNumber": "ABCDE****F",
        "maskedAadhaarNumber": "XXXX-XXXX-8921",
        "dateOfBirth": "15 May 1995",
        "bankAdded": true,
        "bankName": "State Bank of India",
        "maskedAccountNumber": "XXXXXX7890",
        "ifscCode": "SBIN0001234",
        "primaryBankDisplay": "State Bank of India (XXXXXX7890) · Primary",
        "companyName": null,
        "designation": "Individual Investor"
      }
    };

    test('MobileProfileOverviewData.fromJson parses sample backend response correctly', () {
      final dataMap = profileJsonSample['data'] as Map<String, dynamic>;
      final profile = MobileProfileOverviewData.fromJson(dataMap);

      expect(profile.userId, 1);
      expect(profile.memberId, 'ATG-M-1001');
      expect(profile.fullName, 'Sairam V');
      expect(profile.email, 'sairam.v@atirathgroup.com');
      expect(profile.mobileNumber, '9876543210');
      expect(profile.accountType, 'INDIVIDUAL');
      expect(profile.status, 'ACTIVE');
      expect(profile.memberSince, '15 Oct 2026');
      expect(profile.avatarInitials, 'SV');
      expect(profile.kycCompleted, isTrue);
      expect(profile.kycStatus, 'VERIFIED');
      expect(profile.kycBadgeText, 'KYC Verified');
      expect(profile.kycBadgeColor, 'green');
      expect(profile.tradingEligible, isTrue);
      expect(profile.panNumber, 'ABCDE****F');
      expect(profile.maskedAadhaarNumber, 'XXXX-XXXX-8921');
      expect(profile.dateOfBirth, '15 May 1995');
      expect(profile.bankAdded, isTrue);
      expect(profile.bankName, 'State Bank of India');
      expect(profile.maskedAccountNumber, 'XXXXXX7890');
      expect(profile.ifscCode, 'SBIN0001234');
      expect(profile.primaryBankDisplay, 'State Bank of India (XXXXXX7890) · Primary');
      expect(profile.companyName, isNull);
      expect(profile.designation, 'Individual Investor');
    });

    test('MobileProfileOverviewData.fromJson handles nulls and empty gracefully', () {
      final profile = MobileProfileOverviewData.fromJson({});

      expect(profile.userId, 0);
      expect(profile.memberId, '');
      expect(profile.fullName, '');
      expect(profile.email, '');
      expect(profile.kycCompleted, isFalse);
      expect(profile.tradingEligible, isFalse);
      expect(profile.bankAdded, isFalse);
      expect(profile.companyName, isNull);
    });

    test('MobileProfileApiService.getProfileOverview fetches successfully', () async {
      ApiClient.instance.setHttpClient(MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, endsWith('/profile/mobile/overview'));
        return http.Response(
          jsonEncode(profileJsonSample),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }));

      final resp = await MobileProfileApiService.instance.getProfileOverview();

      expect(resp.success, isTrue);
      expect(resp.data, isNotNull);
      expect(resp.data!.memberId, 'ATG-M-1001');
      expect(resp.data!.fullName, 'Sairam V');
      expect(resp.data!.tradingEligible, isTrue);
    });

    test('MobileProfileApiService.getProfileOverview falls back to /mobile/profile on 404', () async {
      int callCount = 0;
      ApiClient.instance.setHttpClient(MockClient((request) async {
        callCount++;
        if (request.url.path.contains('/profile/mobile/overview')) {
          return http.Response('{"error": "Not Found"}', 404,
              headers: {'content-type': 'application/json; charset=utf-8'});
        }
        if (request.url.path.contains('/mobile/profile')) {
          return http.Response(
            jsonEncode(profileJsonSample),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('{"error": "Not Found"}', 404);
      }));

      final resp = await MobileProfileApiService.instance.getProfileOverview();

      expect(resp.success, isTrue);
      expect(resp.data?.memberId, 'ATG-M-1001');
      expect(callCount, greaterThan(1));
    });
  });

  group('Module 4: KYC Management Model & Service Tests', () {
    const kycJsonSample = {
      "success": true,
      "message": "Mobile KYC details retrieved successfully",
      "data": {
        "userId": 1,
        "memberId": "ATG-M-1001",
        "fullName": "Sairam V",
        "accountType": "INDIVIDUAL",
        "kycStatus": "VERIFIED",
        "statusBadgeTitle": "KYC Tier-1 Fully Verified",
        "statusBadgeSubtitle": "Eligible to buy, sell, and transfer shares in all Atirath Group entities.",
        "statusColor": "green",
        "eligibleToTrade": true,
        "completionPercentage": 100,
        "panNumberMasked": "ABCDE****F",
        "nameOnPan": "Sairam V",
        "panStatus": "Verified via NSDL Database",
        "panVerified": true,
        "aadhaarNumberMasked": "XXXX-XXXX-8921",
        "aadhaarAuthMethod": "OTP based Biometric e-KYC",
        "verifiedAddress": "Hyderabad, Telangana (Registered Address)",
        "aadhaarVerified": true,
        "bankName": "State Bank of India",
        "accountNumberMasked": "XXXXXX7890",
        "ifscCode": "SBIN0001234",
        "internalDpId": "IN302001-10000001",
        "bankVerified": true
      }
    };

    test('MobileKycData.fromJson parses sample backend response correctly', () {
      final dataMap = kycJsonSample['data'] as Map<String, dynamic>;
      final kyc = MobileKycData.fromJson(dataMap);

      expect(kyc.userId, 1);
      expect(kyc.memberId, 'ATG-M-1001');
      expect(kyc.fullName, 'Sairam V');
      expect(kyc.accountType, 'INDIVIDUAL');
      expect(kyc.kycStatus, 'VERIFIED');
      expect(kyc.statusBadgeTitle, 'KYC Tier-1 Fully Verified');
      expect(kyc.statusBadgeSubtitle, 'Eligible to buy, sell, and transfer shares in all Atirath Group entities.');
      expect(kyc.statusColor, 'green');
      expect(kyc.eligibleToTrade, isTrue);
      expect(kyc.completionPercentage, 100);
      expect(kyc.panNumberMasked, 'ABCDE****F');
      expect(kyc.nameOnPan, 'Sairam V');
      expect(kyc.panStatus, 'Verified via NSDL Database');
      expect(kyc.panVerified, isTrue);
      expect(kyc.aadhaarNumberMasked, 'XXXX-XXXX-8921');
      expect(kyc.aadhaarAuthMethod, 'OTP based Biometric e-KYC');
      expect(kyc.verifiedAddress, 'Hyderabad, Telangana (Registered Address)');
      expect(kyc.aadhaarVerified, isTrue);
      expect(kyc.bankName, 'State Bank of India');
      expect(kyc.accountNumberMasked, 'XXXXXX7890');
      expect(kyc.ifscCode, 'SBIN0001234');
      expect(kyc.internalDpId, 'IN302001-10000001');
      expect(kyc.bankVerified, isTrue);
    });

    test('MobileKycSubmitRequest.toJson formats request body accurately', () {
      const req = MobileKycSubmitRequest(
        panNumber: 'ABCDE1234F',
        panFullName: 'Sairam V',
        aadhaarNumber: '123456789012',
        dateOfBirth: '1995-05-15',
        bankName: 'State Bank of India',
        accountNumber: '1234567890',
        ifscCode: 'SBIN0001234',
      );

      final json = req.toJson();
      expect(json['panNumber'], 'ABCDE1234F');
      expect(json['panFullName'], 'Sairam V');
      expect(json['aadhaarNumber'], '123456789012');
      expect(json['dateOfBirth'], '1995-05-15');
      expect(json['bankName'], 'State Bank of India');
      expect(json['accountNumber'], '1234567890');
      expect(json['ifscCode'], 'SBIN0001234');
    });

    test('MobileProfileApiService.getKycDetails fetches successfully', () async {
      ApiClient.instance.setHttpClient(MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, endsWith('/profile/mobile/kyc'));
        return http.Response(
          jsonEncode(kycJsonSample),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }));

      final resp = await MobileProfileApiService.instance.getKycDetails();

      expect(resp.success, isTrue);
      expect(resp.data, isNotNull);
      expect(resp.data!.kycStatus, 'VERIFIED');
      expect(resp.data!.panVerified, isTrue);
      expect(resp.data!.aadhaarVerified, isTrue);
      expect(resp.data!.bankVerified, isTrue);
      expect(resp.data!.internalDpId, 'IN302001-10000001');
    });

    test('MobileProfileApiService.getKycDetails falls back to /mobile/kyc on 404', () async {
      int callCount = 0;
      ApiClient.instance.setHttpClient(MockClient((request) async {
        callCount++;
        if (request.url.path.contains('/profile/mobile/kyc')) {
          return http.Response('{"error": "Not Found"}', 404,
              headers: {'content-type': 'application/json; charset=utf-8'});
        }
        if (request.url.path.contains('/mobile/kyc')) {
          return http.Response(
            jsonEncode(kycJsonSample),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('{"error": "Not Found"}', 404);
      }));

      final resp = await MobileProfileApiService.instance.getKycDetails();

      expect(resp.success, isTrue);
      expect(resp.data?.internalDpId, 'IN302001-10000001');
      expect(callCount, greaterThan(1));
    });

    test('MobileProfileApiService.submitKyc posts successfully', () async {
      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.method == 'POST') {
          expect(request.url.path, endsWith('/profile/mobile/kyc'));
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['panNumber'], 'ABCDE1234F');
          expect(body['panFullName'], 'Sairam V');
          return http.Response(
            jsonEncode({
              "success": true,
              "message": "KYC details submitted successfully",
              "data": kycJsonSample['data'],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        } else {
          return http.Response(
            jsonEncode({"success": true, "data": {}}),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
      }));

      const req = MobileKycSubmitRequest(
        panNumber: 'ABCDE1234F',
        panFullName: 'Sairam V',
        aadhaarNumber: '123456789012',
        dateOfBirth: '1995-05-15',
        bankName: 'State Bank of India',
        accountNumber: '1234567890',
        ifscCode: 'SBIN0001234',
      );

      final resp = await MobileProfileApiService.instance.submitKyc(req);
      expect(resp.success, isTrue);
      expect(resp.message, 'KYC details submitted successfully');
      expect(resp.data?['bankVerified'], isTrue);
    });
  });

  group('Mobile Profile & Settings Screens 1-6 API Integration Tests', () {
    test('Screen 1: Bank accounts parses accountNo, settlementNote, canAddAccount and supports add/primary', () async {
      final bankDto = {
        'success': true,
        'message': 'OK',
        'data': {
          'accounts': [
            {
              'accountId': 101,
              'bankName': 'State Bank of India',
              'accountNo': 'XXXXXX7890',
              'accountType': 'Savings',
              'ifscCode': 'SBIN0001234',
              'upiId': 'sairam@sbi',
              'status': 'VERIFIED',
              'holderName': 'Sairam V',
              'isPrimary': true,
            }
          ],
          'settlementNote': 'Verified accounts are used for payouts.',
          'canAddAccount': true,
        }
      };

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.method == 'GET' && request.url.path.endsWith('/profile/mobile/bank-accounts')) {
          return http.Response(jsonEncode(bankDto), 200, headers: {'content-type': 'application/json'});
        }
        if (request.method == 'POST' && request.url.path.endsWith('/profile/mobile/bank-accounts')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['bankName'], 'Axis Bank');
          expect(body['accountNumber'], '9988776655');
          expect(body['ifscCode'], 'UTIB0000123');
          return http.Response(jsonEncode(bankDto), 200, headers: {'content-type': 'application/json'});
        }
        if (request.method == 'PUT' && request.url.path.endsWith('/profile/mobile/bank-accounts/101/primary')) {
          return http.Response(jsonEncode(bankDto), 200, headers: {'content-type': 'application/json'});
        }
        return http.Response('{"success":true,"data":{}}', 200, headers: {'content-type': 'application/json'});
      }));

      final getResp = await MobileProfileApiService.instance.getBankAccountsPage();
      expect(getResp.success, isTrue);
      expect(getResp.data!.accounts.length, 1);
      expect(getResp.data!.accounts.first.accountNumber, 'XXXXXX7890');
      expect(getResp.data!.accounts.first.holderName, 'Sairam V');
      expect(getResp.data!.settlementNote, 'Verified accounts are used for payouts.');
      expect(getResp.data!.canAddAccount, isTrue);

      final addResp = await MobileProfileApiService.instance.addBankAccount({
        'bankName': 'Axis Bank',
        'accountNumber': '9988776655',
        'ifscCode': 'UTIB0000123',
      });
      expect(addResp.success, isTrue);

      final primaryResp = await MobileProfileApiService.instance.setPrimaryBankAccount(101);
      expect(primaryResp.success, isTrue);
    });

    test('Screen 2: Security settings parses MobileSecurityDto and sends ?enable= query param for 2fa/login-alerts', () async {
      final secDto = {
        'success': true,
        'data': {
          'lastPasswordChange': '2 weeks ago',
          'biometricSupported': true,
          'biometricEnabled': false,
          'twoFactorEnabled': true,
          'twoFactorSubtitle': 'Authenticator app active',
          'loginAlertsEnabled': false,
          'loginAlertsSubtitle': 'Disabled by user',
          'activeDevicesCount': 2,
          'activeDevicesSummary': 'Pixel 8 (Current) · 2 total',
        }
      };

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.method == 'GET' && request.url.path.endsWith('/profile/mobile/security')) {
          return http.Response(jsonEncode(secDto), 200, headers: {'content-type': 'application/json'});
        }
        if (request.method == 'PUT' && request.url.path.endsWith('/profile/mobile/security/2fa')) {
          expect(request.url.queryParameters['enable'], 'false');
          return http.Response(jsonEncode(secDto), 200, headers: {'content-type': 'application/json'});
        }
        if (request.method == 'PUT' && request.url.path.endsWith('/profile/mobile/security/login-alerts')) {
          expect(request.url.queryParameters['enable'], 'true');
          return http.Response(jsonEncode(secDto), 200, headers: {'content-type': 'application/json'});
        }
        return http.Response('{"error":"Not Found"}', 404);
      }));

      final secResp = await MobileProfileApiService.instance.getSecuritySettings();
      expect(secResp.success, isTrue);
      expect(secResp.data!.lastPasswordChanged, '2 weeks ago');
      expect(secResp.data!.twoFactorEnabled, isTrue);
      expect(secResp.data!.twoFactorSubtitle, 'Authenticator app active');
      expect(secResp.data!.loginAlertsEnabled, isFalse);
      expect(secResp.data!.activeDevicesCount, 2);
      expect(secResp.data!.activeDevicesSummary, 'Pixel 8 (Current) · 2 total');

      final t2fa = await MobileProfileApiService.instance.toggle2fa(false);
      expect(t2fa.success, isTrue);

      final tla = await MobileProfileApiService.instance.toggleLoginAlerts(true);
      expect(tla.success, isTrue);
    });

    test('Screen 3: Active devices parses MobileActiveDevicesDto and supports delete/sign-out-all', () async {
      final devDto = {
        'success': true,
        'data': {
          'totalDevices': 2,
          'infoText': '2 active sessions',
          'devices': [
            {
              'deviceId': 'dev-1',
              'name': 'Pixel 8 Pro',
              'os': 'Android 15',
              'lastActive': 'Active now',
              'deviceType': 'MOBILE',
              'location': 'Hyderabad',
              'ipAddress': '10.0.0.1',
              'isCurrent': true,
            },
            {
              'deviceId': 'dev-2',
              'name': 'Chrome Desktop',
              'os': 'Windows 11',
              'lastActive': '2 hours ago',
              'deviceType': 'DESKTOP',
              'location': 'Bengaluru',
              'ipAddress': '10.0.0.2',
              'isCurrent': false,
            },
          ],
        }
      };

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.method == 'GET' && request.url.path.endsWith('/profile/mobile/devices')) {
          return http.Response(jsonEncode(devDto), 200, headers: {'content-type': 'application/json'});
        }
        if (request.method == 'DELETE' && request.url.path.endsWith('/profile/mobile/devices/dev-2')) {
          return http.Response(jsonEncode(devDto), 200, headers: {'content-type': 'application/json'});
        }
        if (request.method == 'POST' && request.url.path.endsWith('/profile/mobile/devices/sign-out-all')) {
          return http.Response('{"success":true,"message":"Signed out","data":{}}', 200, headers: {'content-type': 'application/json'});
        }
        return http.Response('{"error":"Not Found"}', 404);
      }));

      final devResp = await MobileProfileApiService.instance.getActiveDevicesPage();
      expect(devResp.success, isTrue);
      expect(devResp.data!.totalDevices, 2);
      expect(devResp.data!.infoText, '2 active sessions');
      expect(devResp.data!.devices.first.deviceName, 'Pixel 8 Pro');
      expect(devResp.data!.devices.last.deviceType, 'DESKTOP');

      final delResp = await MobileProfileApiService.instance.signOutDevice('dev-2');
      expect(delResp.success, isTrue);

      final allResp = await MobileProfileApiService.instance.signOutAllDevices();
      expect(allResp.success, isTrue);
    });

    test('Screen 5: Documents parses MobileDocumentsDto groups cleanly', () async {
      final docsDto = {
        'success': true,
        'data': {
          'groups': [
            {
              'categoryKey': 'KYC',
              'groupTitle': 'KYC DOCUMENTS',
              'documents': [
                {
                  'documentId': 'doc-1',
                  'title': 'PAN Verification Certificate',
                  'subtitle': 'Verified NSDL',
                  'fileFormat': 'PDF',
                  'fileSize': '120 KB',
                  'downloadUrl': 'https://example.com/pan.pdf',
                  'verified': true,
                }
              ],
            }
          ],
        }
      };

      ApiClient.instance.setHttpClient(MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, endsWith('/profile/mobile/documents'));
        return http.Response(jsonEncode(docsDto), 200, headers: {'content-type': 'application/json'});
      }));

      final resp = await MobileProfileApiService.instance.getDocumentsGrouped();
      expect(resp.success, isTrue);
      expect(resp.data!.groups.length, 1);
      expect(resp.data!.groups.first.groupTitle, 'KYC DOCUMENTS');
      expect(resp.data!.groups.first.documents.first.name, 'PAN Verification Certificate');
      expect(resp.data!.groups.first.documents.first.fileType, 'PDF');
      expect(resp.data!.groups.first.documents.first.fileSize, '120 KB');
      expect(resp.data!.groups.first.documents.first.verified, isTrue);
    });

    test('Screen 6: App settings parses MobileSettingsDto and sends activeTheme on PUT', () async {
      final settingsDto = {
        'success': true,
        'data': {
          'activeTheme': 'Dark',
          'language': 'English (IN)',
          'currency': 'INR',
          'tradeAlerts': true,
          'negotiationUpdates': false,
          'escrowAlerts': true,
          'portfolioAlerts': false,
          'marketUpdates': true,
          'securityAlerts': true,
          'appVersion': 'v3.0.0',
        }
      };

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.method == 'GET' && request.url.path.endsWith('/profile/mobile/settings')) {
          return http.Response(jsonEncode(settingsDto), 200, headers: {'content-type': 'application/json'});
        }
        if (request.method == 'PUT' && request.url.path.endsWith('/profile/mobile/settings')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['activeTheme'], 'Dark');
          expect(body.containsKey('theme'), isFalse);
          return http.Response(jsonEncode(settingsDto), 200, headers: {'content-type': 'application/json'});
        }
        return http.Response('{"error":"Not Found"}', 404);
      }));

      final getResp = await MobileProfileApiService.instance.getAppSettings();
      expect(getResp.success, isTrue);
      expect(getResp.data!.theme, 'Dark');
      expect(getResp.data!.language, 'English (IN)');
      expect(getResp.data!.currency, 'INR');
      expect(getResp.data!.appVersion, 'v3.0.0');
      expect(getResp.data!.negotiationUpdates, isFalse);

      final putResp = await MobileProfileApiService.instance.updateAppSettings(getResp.data!.toJson());
      expect(putResp.success, isTrue);
      expect(putResp.data!.theme, 'Dark');
    });
  });
}
