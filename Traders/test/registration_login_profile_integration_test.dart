import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/core/auth_service.dart';
import 'package:traders/models/registration_data.dart';
import 'package:traders/screens/home_dashboard_screen.dart';
import 'package:traders/screens/profile_screen.dart';
import 'package:traders/screens/sign_in_screen.dart';
import 'package:traders/services/api_client.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    final mockClient = MockClient((request) async {
      if (request.url.path.contains('/api/v1/auth/mobile/login')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        if (body['identifier'] == '9988776655' && body['password'] == 'MyPassword@123') {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Login successful',
              'data': {
                'accessToken': 'mock_token',
                'refreshToken': 'mock_refresh',
                'user': {
                  'userId': 99,
                  'accountType': 'INDIVIDUAL',
                  'displayName': 'Venkatesh Rao',
                  'mobileNumber': '9988776655',
                  'email': 'venkatesh.rao@atirath.com',
                  'status': 'ACTIVE',
                  'kycCompleted': true,
                  'bankAdded': false,
                }
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'success': false,
            'message': 'Invalid credentials',
            'data': null,
          }),
          400,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response(
        jsonEncode({
          'success': true,
          'message': 'OK',
          'data': null,
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    ApiClient.instance.setHttpClient(mockClient);
  });

  tearDown(() {
    ApiClient.instance.resetHttpClient();
  });

  testWidgets('SignInScreen authenticates against newly registered user credentials',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // 1. Simulate a new user registering
    final regData = RegistrationData(
      fullName: 'Venkatesh Rao',
      emailAddress: 'venkatesh.rao@atirath.com',
      mobileNumber: '9988776655',
      dateOfBirth: '15 Aug 1995',
      country: 'India',
      panNumber: 'ABCDE5678Z',
      password: 'MyPassword@123',
      confirmPassword: 'MyPassword@123',
    );

    AuthService.instance.registerUser(regData);

    // Verify user in AuthService
    final user = AuthService.instance.currentUser;
    expect(user.fullName, 'Venkatesh Rao');
    expect(user.email, 'venkatesh.rao@atirath.com');
    expect(user.mobileNumber, '9988776655');
    expect(user.initials, 'VR');
    expect(user.panNumber, 'ABCDE5678Z');

    // 2. Open SignInScreen prefilled with registered mobile
    await tester.pumpWidget(
      const MaterialApp(
        home: SignInScreen(
          initialIdentifier: '9988776655',
          initialTab: 0,
        ),
      ),
    );

    expect(find.text('9988776655'), findsOneWidget);

    // Enter wrong password
    final passwordField = find.byType(TextField).last;
    await tester.enterText(passwordField, 'WrongPass@999');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Verify error for wrong password
    expect(find.text('Incorrect password. Please enter the password you registered with.'), findsOneWidget);

    // Enter correct password and sign in
    await tester.enterText(passwordField, 'MyPassword@123');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign In'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 600));

    // Successfully moves to OTP verification for registered mobile number
    expect(find.text('Verify Your OTP'), findsOneWidget);
    expect(find.text('+91 9988776655'), findsOneWidget);
  });

  testWidgets('ProfileScreen and HomeDashboard dynamically display registered user details',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final regData = RegistrationData(
      fullName: 'Venkatesh Rao',
      emailAddress: 'venkatesh.rao@atirath.com',
      mobileNumber: '9988776655',
      dateOfBirth: '15 Aug 1995',
      country: 'India',
      panNumber: 'ABCDE5678Z',
      password: 'MyPassword@123',
      confirmPassword: 'MyPassword@123',
    );

    AuthService.instance.registerUser(regData);

    // Verify ProfileScreen displays the registered details
    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Venkatesh Rao'), findsWidgets);
    expect(find.text('venkatesh.rao@atirath.com'), findsWidgets);
    expect(find.text('+91 99887 76655'), findsWidgets);
    expect(find.text('15 Aug 1995'), findsOneWidget);
    expect(find.text('ABCDE5678Z'), findsOneWidget);
    expect(find.text('VR'), findsWidgets);

    // Verify HomeDashboardScreen displays registered user greeting and initials
    await tester.pumpWidget(
      const MaterialApp(
        home: HomeDashboardScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good morning,'), findsOneWidget);
    expect(find.text('Venkatesh Rao'), findsOneWidget);
    expect(find.text('VR'), findsOneWidget);
  });
}
