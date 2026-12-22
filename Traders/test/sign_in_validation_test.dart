import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/core/auth_service.dart';
import 'package:traders/screens/sign_in_screen.dart';
import 'package:traders/screens/biometric_setup_screen.dart';

void main() {
  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await AuthService.instance.disableBiometric();
  });

  testWidgets('SignInScreen displays validation error when password is empty or invalid',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: SignInScreen(),
      ),
    );

    // Enter valid mobile number so password validation is tested
    final phoneField = find.byType(TextField).first;
    await tester.enterText(phoneField, '9876543210');
    await tester.pumpAndSettle();

    // Tap "Sign In" with empty password
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Verify password error is displayed inside the box
    expect(find.text('Please enter your password'), findsOneWidget);

    // Enter weak password '123'
    final passwordField = find.byType(TextField).last;
    await tester.enterText(passwordField, '123');
    await tester.pumpAndSettle();

    // Password criteria checklist is displayed inside the box
    expect(find.text('At least 8 characters'), findsOneWidget);
    expect(find.text('Upper & lowercase letters'), findsOneWidget);
    expect(find.text('Include a number'), findsOneWidget);
    expect(find.text('Include a special character'), findsOneWidget);

    // Tap "Sign In" with weak password
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Password does not meet the required criteria'), findsOneWidget);
  });

  testWidgets('SignInScreen validates email and mobile number fields',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: SignInScreen(),
      ),
    );

    // Clear mobile number
    final phoneField = find.byType(TextField).first;
    await tester.enterText(phoneField, '');
    await tester.pumpAndSettle();

    // Tap "Sign In"
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your mobile number'), findsOneWidget);

    // Enter invalid mobile number
    await tester.enterText(phoneField, '12345');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid 10-digit mobile number'), findsOneWidget);

    // Switch to Email tab
    await tester.tap(find.text('Email'));
    await tester.pumpAndSettle();

    // Tap "Sign In" with empty email
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your corporate email'), findsOneWidget);

    // Enter invalid email
    final emailField = find.byType(TextField).first;
    await tester.enterText(emailField, 'notanemail');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address'), findsOneWidget);
  });

  testWidgets('SignInScreen has Remember Me checkbox opposite to Forgot Password and toggles state',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: SignInScreen(),
      ),
    );

    // Verify Remember Me text and Checkbox exist alongside Forgot Password
    expect(find.text('Remember Me'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);

    // Initial state is unchecked
    Checkbox checkbox = tester.widget(find.byType(Checkbox));
    expect(checkbox.value, isFalse);

    // Tap Remember Me
    await tester.tap(find.text('Remember Me'));
    await tester.pumpAndSettle();

    // Verify checked
    checkbox = tester.widget(find.byType(Checkbox));
    expect(checkbox.value, isTrue);

    // Tap again to uncheck
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    checkbox = tester.widget(find.byType(Checkbox));
    expect(checkbox.value, isFalse);
  });

  testWidgets('SignInScreen initially hides Sign in with Biometrics and OR divider on fresh install',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: SignInScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Biometric is not enabled initially -> button and OR divider must be hidden
    expect(find.text('Sign in with Biometrics'), findsNothing);
    expect(find.text('OR'), findsNothing);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('SignInScreen displays Sign in with Biometrics and OR divider once enabled',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // Enable biometrics
    await AuthService.instance.enableBiometric(
      identifier: '9876543210',
      password: 'Password@123',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: SignInScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Button and OR divider must be visible now
    expect(find.text('Sign in with Biometrics'), findsOneWidget);
    expect(find.text('OR'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('BiometricSetupScreen displays all layout elements correctly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: BiometricSetupScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify BiometricSetupScreen content
    expect(find.text('Set Up Biometric Login'), findsOneWidget);
    expect(
      find.text('Enable biometric authentication for a faster,\nsafer and more convenient login experience.'),
      findsOneWidget,
    );
    expect(find.text('Use your fingerprint or face ID'), findsOneWidget);
    expect(find.text('to securely access your account'), findsOneWidget);
    expect(find.text('Secure Access'), findsOneWidget);
    expect(find.text('Faster Login'), findsOneWidget);
    expect(find.text('Your Privacy'), findsOneWidget);
    expect(find.text('Enable Biometric Login'), findsOneWidget);
    expect(find.text('Skip for Now'), findsNothing);
    expect(find.text('You can enable this later from Settings.'), findsOneWidget);
  });

  testWidgets('SignInScreen mobile number field shows placeholder and no flag/dropdown icon',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: SignInScreen(),
      ),
    );

    // Verify +91 is present
    expect(find.text('+91'), findsOneWidget);

    // Verify flag and dropdown arrow are NOT present
    expect(find.text('🇮🇳'), findsNothing);
    expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsNothing);

    // Verify TextField has placeholder '98765 43210'
    final phoneField = tester.widget<TextField>(find.byType(TextField).first);
    expect(phoneField.controller?.text, isEmpty);
    expect(phoneField.decoration?.hintText, '98765 43210');
  });
}
