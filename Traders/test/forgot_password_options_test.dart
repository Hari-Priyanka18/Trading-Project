import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/core/auth_service.dart';
import 'package:traders/screens/forgot_password_screen.dart';
import 'package:traders/screens/sign_in_screen.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ForgotPasswordScreen mirrors web app flow: Toggle Email/Mobile, validate registration, and reset password',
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

    // 1. Tap "Forgot Password?" on SignInScreen
    final forgotPasswordBtn = find.text('Forgot Password?');
    expect(forgotPasswordBtn, findsOneWidget);
    await tester.tap(forgotPasswordBtn);
    await tester.pumpAndSettle();

    // 2. Verify ForgotPasswordScreen opened with web-matching layout
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Back to Login'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mobile Number'), findsOneWidget);

    // 3. Switch to Mobile Number tab
    await tester.tap(find.text('Mobile Number'));
    await tester.pumpAndSettle();

    expect(find.text('Proceed'), findsOneWidget);
    expect(find.text('Use Email Instead'), findsOneWidget);
    expect(find.text('+91'), findsOneWidget);

    // 4. Test invalid Mobile Number format
    final mobileField = find.byType(TextField);
    expect(mobileField, findsOneWidget);
    await tester.enterText(mobileField, '12345');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Proceed'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a valid 10-digit mobile number'), findsOneWidget);

    // 5. Test REGISTERED Mobile Number (default user: 9876543210)
    await tester.enterText(mobileField, '9876543210');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Proceed'));
    await tester.pump();
    await tester.pumpAndSettle();

    // 6. Verify transition to Step 2 (Verify OTP)
    expect(find.text('Verify OTP'), findsNWidgets(2)); // Title + button
    expect(find.textContaining('+91 9876543210'), findsAtLeastNWidgets(1));

    // Enter wrong 6-digit OTP first and verify error message
    for (int i = 0; i < 6; i++) {
      await tester.enterText(
        find.byKey(ValueKey('forgot_otp_digit_$i')),
        '${i + 2}',
      );
    }
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.textContaining('Invalid OTP'), findsOneWidget);

    // Enter valid 6-digit OTP (123456) -> auto-verifies & navigates to Create New Password
    for (int i = 0; i < 6; i++) {
      await tester.enterText(
        find.byKey(ValueKey('forgot_otp_digit_$i')),
        '${i + 1}',
      );
    }
    await tester.pump();
    await tester.pumpAndSettle();

    // 7. Verify transition to Step 3 (Create New Password)
    expect(find.text('Create New Password'), findsOneWidget);
    expect(find.text('Setting new password for 9876543210'), findsOneWidget);
    expect(find.text('Minimum 8 characters'), findsOneWidget);
    expect(find.text('At least one uppercase letter'), findsOneWidget);
    expect(find.text('At least one lowercase letter'), findsOneWidget);
    expect(find.text('At least one number'), findsOneWidget);
    expect(find.text('At least one special character (e.g. ! @ # \$ %)'), findsOneWidget);
    expect(find.text('Reset Password'), findsOneWidget);

    // 8. Enter New Password and Confirm Password
    final textFields = find.byType(TextField);
    expect(textFields, findsNWidgets(2));

    final newPassField = textFields.at(0);
    final confirmPassField = textFields.at(1);

    await tester.enterText(newPassField, 'NewSecret@123');
    await tester.enterText(confirmPassField, 'NewSecret@123');
    await tester.pumpAndSettle();

    // 9. Submit Reset Password
    await tester.tap(find.text('Reset Password'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Password reset successfully! Redirecting to login...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    // 10. Successfully redirected to SignInScreen
    expect(find.byType(SignInScreen), findsOneWidget);

    // 11. Verify password updated in AuthService
    final user = AuthService.instance.findUser('9876543210', isMobile: true);
    expect(user?.password, equals('NewSecret@123'));
  });

  testWidgets('ForgotPasswordScreen Email flow sends OTP, verifies OTP, and transitions to Reset Password',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: ForgotPasswordScreen(initialMethod: 'email'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Proceed'), findsOneWidget);

    // Test invalid email format
    final emailField = find.byType(TextField).first;
    await tester.enterText(emailField, 'notanemail');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Proceed'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter a valid email address'), findsOneWidget);

    // Test registered email (sairam@example.com)
    await tester.enterText(emailField, 'sairam@example.com');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Proceed'));
    await tester.pump();
    await tester.pumpAndSettle();

    // Verify transition to OTP step for email
    expect(find.text('Verify OTP'), findsNWidgets(2));
    expect(find.textContaining('sairam@example.com'), findsAtLeastNWidgets(1));

    // Enter valid 6-digit OTP (123456)
    for (int i = 0; i < 6; i++) {
      await tester.enterText(
        find.byKey(ValueKey('forgot_otp_digit_$i')),
        '${i + 1}',
      );
    }
    await tester.pump();
    await tester.pumpAndSettle();

    // Transition to Reset Password step
    expect(find.text('Create New Password'), findsOneWidget);
    expect(find.text('Setting new password for sairam@example.com'), findsOneWidget);
  });
}
