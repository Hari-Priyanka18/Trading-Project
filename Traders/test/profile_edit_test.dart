import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/core/auth_service.dart';
import 'package:traders/screens/profile_screen.dart';
import 'package:traders/services/api_client.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    final mockClient = MockClient((request) async {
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

    AuthService.instance.setCurrentUser(const UserModel(
      userId: 1,
      fullName: 'Siva Sai Ram',
      email: 'sairam@example.com',
      mobileNumber: '9876543210',
      dateOfBirth: '12 Mar 2000',
      country: 'India',
      panNumber: 'ABCDE1234F',
      address: 'Plot No. 123, Jubilee Hills, Hyderabad',
      kycCompleted: true,
    ));
  });

  tearDown(() {
    ApiClient.instance.resetHttpClient();
  });

  testWidgets('Personal Information edit opens bottom sheet and saves changes', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileScreen(isFigmaScreen9: false),
      ),
    );
    await tester.pumpAndSettle();

    // Verify initial values on screen
    expect(find.text('Siva Sai Ram'), findsWidgets);
    expect(find.text('ABCDE1234F'), findsOneWidget);

    // Find and tap the Edit button for Personal Information
    final personalEditFinder = find.widgetWithText(GestureDetector, 'Edit').first;
    await tester.tap(personalEditFinder);
    await tester.pumpAndSettle();

    // Verify bottom sheet title is visible
    expect(find.text('Edit Personal Information'), findsOneWidget);

    // Find TextFields in the bottom sheet
    final nameField = find.widgetWithText(TextField, 'Siva Sai Ram');
    expect(nameField, findsOneWidget);

    // Edit full name
    await tester.enterText(nameField, 'Rajesh Kumar');
    await tester.pump();

    // Tap Save Changes
    final saveButton = find.widgetWithText(ElevatedButton, 'Save Changes');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Verify bottom sheet is dismissed and new name is reflected on ProfileScreen
    expect(find.text('Edit Personal Information'), findsNothing);
    expect(find.text('Rajesh Kumar'), findsWidgets);
    expect(AuthService.instance.currentUser.fullName, 'Rajesh Kumar');
  });

  testWidgets('Contact Information edit opens bottom sheet and saves changes', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileScreen(isFigmaScreen9: false),
      ),
    );
    await tester.pumpAndSettle();

    // Verify initial email is on screen
    expect(find.text('sairam@example.com'), findsWidgets);

    // Find and tap the Edit button for Contact Information (second Edit button in original mode)
    final editButtons = find.widgetWithText(GestureDetector, 'Edit');
    expect(editButtons, findsNWidgets(2));
    await tester.ensureVisible(editButtons.at(1));
    await tester.tap(editButtons.at(1));
    await tester.pumpAndSettle();

    // Verify bottom sheet title is visible
    expect(find.text('Edit Contact Information'), findsOneWidget);

    // Find email field
    final emailField = find.widgetWithText(TextField, 'sairam@example.com');
    expect(emailField, findsOneWidget);

    // Edit email address
    await tester.enterText(emailField, 'rajesh.kumar@example.com');
    await tester.pump();

    // Tap Save Changes
    final saveButton = find.widgetWithText(ElevatedButton, 'Save Changes');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    // Verify bottom sheet is dismissed and new email is reflected on ProfileScreen
    expect(find.text('Edit Contact Information'), findsNothing);
    expect(find.text('rajesh.kumar@example.com'), findsWidgets);
    expect(AuthService.instance.currentUser.email, 'rajesh.kumar@example.com');
  });
}
