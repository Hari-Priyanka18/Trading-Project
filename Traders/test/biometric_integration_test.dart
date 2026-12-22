import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/core/api_config.dart';
import 'package:traders/core/auth_service.dart';
import 'package:traders/models/registration_data.dart';
import 'package:traders/screens/biometric_setup_screen.dart';
import 'package:traders/screens/more_screen.dart';
import 'package:traders/screens/profile_screen.dart';
import 'package:traders/services/api_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    ApiClient.instance.resetHttpClient();
  });

  tearDown(() {
    ApiClient.instance.resetHttpClient();
  });

  group('Biometric Backend & Frontend Integration Tests', () {
    test('ApiConfig has biometric endpoint configured', () {
      expect(ApiConfig.biometricLogin, equals('/api/v1/auth/mobile/biometric/verify'));
      expect(ApiConfig.biometricStatus, equals('/api/v1/auth/mobile/biometric/status'));
      expect(ApiConfig.biometricEnroll, equals('/api/v1/auth/mobile/biometric/enroll'));
      expect(ApiConfig.biometricInitiate, equals('/api/v1/auth/mobile/biometric/initiate'));
      expect(ApiConfig.biometricDeactivate, equals('/api/v1/auth/mobile/biometric/deactivate'));
    });

    test('Biometric login FAILS and does NOT log in when backend server is offline (unreachable)', () async {
      final auth = AuthService.instance;

      // Mock offline backend server (SocketException / unreachable)
      ApiClient.instance.setHttpClient(MockClient((request) async {
        throw const SocketException('Failed host lookup / connection refused: server is offline');
      }));

      // Enable biometric with credentials
      await auth.enableBiometric(
        identifier: '9876543210',
        password: 'Password@123',
      );
      expect(auth.isBiometricEnabled, isTrue);

      // Attempt biometric login while backend server is offline
      final loginResp = await auth.loginWithBiometric();

      // Must strictly FAIL without offline mock bypass!
      expect(loginResp.success, isFalse);
      expect(loginResp.statusCode, equals(0));
      expect(loginResp.errorMessage, contains('Cannot connect to backend server'));
      expect(auth.isAuthenticated, isFalse);
    });

    test('Biometric login SUCCEEDS when backend server verifies challenge successfully', () async {
      final auth = AuthService.instance;

      // Mock online backend server responding with real JWT payload
      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.url.path.contains('/api/v1/auth/mobile/biometric/initiate')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Biometric challenge generated',
              'data': {
                'challenge': 'test_challenge_nonce_abc123',
                'expiresInSeconds': 60,
                'deviceId': 'device_test_123',
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path.contains('/api/v1/auth/mobile/biometric/verify')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Biometric authentication successful',
              'data': {
                'accessToken': 'jwt_real_verified_access_token',
                'refreshToken': 'jwt_real_verified_refresh_token',
                'tokenType': 'Bearer',
                'expiresInSeconds': 86400,
                'user': {
                  'userId': 101,
                  'accountType': 'INDIVIDUAL',
                  'displayName': 'Sairam Vempati',
                  'mobileNumber': '9876543210',
                  'email': 'sairam@example.com',
                  'status': 'ACTIVE',
                  'kycCompleted': true,
                  'bankAdded': true,
                }
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.url.path.contains('/api/v1/auth/mobile/profile')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Profile retrieved successfully',
              'data': {
                'userId': 101,
                'accountType': 'INDIVIDUAL',
                'displayName': 'Sairam Vempati',
                'email': 'sairam@example.com',
                'mobileNumber': '9876543210',
                'status': 'ACTIVE',
                'kycCompleted': true,
                'bankAdded': true,
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response(jsonEncode({'success': false, 'message': 'Not found'}), 404);
      }));

      // Enable biometric
      await auth.enableBiometric(
        identifier: '9876543210',
        password: 'Password@123',
      );

      // Perform Biometric Login
      final loginResp = await auth.loginWithBiometric();

      expect(loginResp.success, isTrue);
      expect(loginResp.data?.accessToken, equals('jwt_real_verified_access_token'));
      expect(auth.currentUser.fullName, equals('Sairam Vempati'));
      expect(auth.currentUser.mobileNumber, equals('9876543210'));
      expect(auth.currentUser.userId, equals(101));
      expect(auth.isAuthenticated, isTrue);
    });

    test('AuthService enables, stores and disables biometric state correctly', () async {
      final auth = AuthService.instance;

      final regData = RegistrationData(
        fullName: 'Ram Mohan',
        emailAddress: 'ram.mohan@atirath.com',
        mobileNumber: '9123456780',
        password: 'Password@123',
      );
      auth.registerUser(regData);

      final enabled = await auth.enableBiometric(
        identifier: '9123456780',
        password: 'Password@123',
      );
      expect(enabled, isTrue);
      expect(auth.isBiometricEnabled, isTrue);
      expect(auth.biometricIdentifier, equals('9123456780'));

      await auth.disableBiometric();
      expect(auth.isBiometricEnabled, isFalse);
      expect(auth.biometricIdentifier, isNull);
    });

    testWidgets('BiometricSetupScreen displays setup elements',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: BiometricSetupScreen(isFromSettings: false),
        ),
      );

      expect(find.text('Set Up Biometric Login'), findsOneWidget);
      expect(find.text('Enable Biometric Login'), findsOneWidget);
      expect(find.text('Skip for Now'), findsNothing);
      expect(find.text('Secure Access'), findsOneWidget);
    });

    testWidgets('ProfileScreen reflects dynamic Biometric Login state',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Ensure enabled
      await AuthService.instance.enableBiometric(identifier: '9876543210', password: 'Password@123');

      await tester.pumpWidget(
        const MaterialApp(
          home: ProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Biometric Login'), findsOneWidget);
      expect(find.text('Enabled'), findsWidgets);

      // Disable biometrics
      await AuthService.instance.disableBiometric();
      await tester.pumpWidget(
        const MaterialApp(
          home: ProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Disabled'), findsWidgets);
    });

    testWidgets('MoreScreen Biometric Unlock toggle synchronizes with AuthService',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await AuthService.instance.enableBiometric(identifier: '9876543210');

      await tester.pumpWidget(
        const MaterialApp(
          home: MoreScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Biometric Unlock'), findsOneWidget);
      final switchFinder = find.byType(Switch).first;
      expect(tester.widget<Switch>(switchFinder).value, isTrue);
    });
  });
}
