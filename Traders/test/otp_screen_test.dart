import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:traders/core/auth_service.dart';
import 'package:traders/screens/otp_screen.dart';
import 'package:traders/screens/verification_screen.dart';
import 'package:traders/services/api_client.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    ApiClient.instance.resetHttpClient();
  });

  tearDown(() {
    ApiClient.instance.resetHttpClient();
  });

  testWidgets('OtpScreen generates OTP on init without Auto-fill SnackBar and verifies manual OTP',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: OtpScreen(contactInfo: '+91 98765 43210'),
      ),
    );
    await tester.pumpAndSettle();

    // Verify OTP generation was triggered and returns default test OTP 123456
    final generatedOtp = AuthService.instance.lastGeneratedOtp;
    expect(generatedOtp, equals('123456'));

    // Verify green OTP Auto-fill SnackBar is NOT displayed
    expect(find.text('Your verification OTP is: $generatedOtp'), findsNothing);
    expect(find.text('Auto-fill'), findsNothing);

    // Enter OTP digits manually
    final textFields = find.byType(TextField);
    expect(textFields, findsNWidgets(6));
    for (int i = 0; i < 6; i++) {
      await tester.enterText(textFields.at(i), generatedOtp![i]);
    }
    await tester.pumpAndSettle();

    // Tap "Verify & Proceed"
    await tester.tap(find.text('Verify & Proceed'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    // Verify successful navigation to VerificationScreen
    expect(find.byType(VerificationScreen), findsOneWidget);
  });

  testWidgets('OtpScreen rejects arbitrary OTP code when it does not match backend OTP',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: OtpScreen(contactInfo: '+91 98765 43210'),
      ),
    );
    await tester.pumpAndSettle();

    // Enter wrong OTP 000000
    final textFields = find.byType(TextField);
    expect(textFields, findsNWidgets(6));
    for (int i = 0; i < 6; i++) {
      await tester.enterText(textFields.at(i), '0');
    }
    await tester.pumpAndSettle();

    // Tap "Verify & Proceed"
    await tester.tap(find.text('Verify & Proceed'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    // Verification must fail and display invalid OTP message
    expect(find.text('Invalid OTP code. Please enter the correct OTP.'), findsOneWidget);
    expect(find.byType(VerificationScreen), findsNothing);
  });

  testWidgets('OtpScreen verifies 123456 via backend API and sends EMAIL channel for email targets',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    String? capturedChannel;
    String? capturedVerifyOtp;
    final mockClient = MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (request.url.path.endsWith('/otp/send')) {
        capturedChannel = body['channel'] as String?;
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OTP sent successfully',
            'data': {
              'success': true,
              'message': 'OTP sent successfully',
              'expiresInSeconds': 60,
              'sessionToken': 'test-session',
              'devOtp': '654321',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path.endsWith('/otp/verify')) {
        capturedVerifyOtp = body['otpCode'] as String?;
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OTP verified successfully',
            'data': true,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('{}', 404);
    });
    ApiClient.instance.setHttpClient(mockClient);

    await tester.pumpWidget(
      const MaterialApp(
        home: OtpScreen(contactInfo: 'sairam.v@atirathgroup.com'),
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedChannel, equals('EMAIL'));

    // Enter universal backend OTP 123456 even though devOtp was 654321
    final textFields = find.byType(TextField);
    const digits = ['1', '2', '3', '4', '5', '6'];
    for (int i = 0; i < 6; i++) {
      await tester.enterText(textFields.at(i), digits[i]);
    }
    await tester.pumpAndSettle();

    await tester.tap(find.text('Verify & Proceed'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(capturedVerifyOtp, equals('123456'));
    expect(find.byType(VerificationScreen), findsOneWidget);
  });

  testWidgets('OtpScreen accepts 123456 in offline fallback when backend is unreachable',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: OtpScreen(contactInfo: '+91 98765 43210'),
      ),
    );
    await tester.pumpAndSettle();

    final textFields = find.byType(TextField);
    const digits = ['1', '2', '3', '4', '5', '6'];
    for (int i = 0; i < 6; i++) {
      await tester.enterText(textFields.at(i), digits[i]);
    }
    await tester.pumpAndSettle();

    await tester.tap(find.text('Verify & Proceed'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.byType(VerificationScreen), findsOneWidget);
  });

  testWidgets('OtpScreen respects explicit backend rejection of 123456 when dev mode is disabled',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final mockClient = MockClient((request) async {
      if (request.url.path.endsWith('/otp/send')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OTP sent successfully',
            'data': {
              'success': true,
              'message': 'OTP sent successfully',
              'expiresInSeconds': 60,
              'sessionToken': 'test-session',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path.endsWith('/otp/verify')) {
        return http.Response(
          jsonEncode({
            'success': false,
            'message': 'Invalid OTP code. Please enter the correct 6-digit code.',
          }),
          400,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('{}', 404);
    });
    ApiClient.instance.setHttpClient(mockClient);

    await tester.pumpWidget(
      const MaterialApp(
        home: OtpScreen(contactInfo: '+91 98765 43210'),
      ),
    );
    await tester.pumpAndSettle();

    final textFields = find.byType(TextField);
    const digits = ['1', '2', '3', '4', '5', '6'];
    for (int i = 0; i < 6; i++) {
      await tester.enterText(textFields.at(i), digits[i]);
    }
    await tester.pumpAndSettle();

    await tester.tap(find.text('Verify & Proceed'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Invalid OTP code. Please enter the correct 6-digit code.'), findsOneWidget);
    expect(find.byType(VerificationScreen), findsNothing);
  });
}

