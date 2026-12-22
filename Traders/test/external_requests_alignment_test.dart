import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:traders/screens/external_requests_screen.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('ExternalRequestsScreen hub renders and navigates to all 5 Figma 8.x screens',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: ExternalRequestsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Title
    expect(find.text('External Member Requests'), findsOneWidget);
    expect(find.text('SECTION 08 — FIGMA SCREENS'), findsOneWidget);

    // Verify All 5 screen chips
    expect(find.text('8.1 Access Request'), findsOneWidget);
    expect(find.text('8.2 Profile'), findsOneWidget);
    expect(find.text('8.3 KYC Review'), findsOneWidget);
    expect(find.text('8.4 Request Status'), findsOneWidget);
    expect(find.text('8.5 Decision'), findsOneWidget);

    // Verify Figma dataset (Se)
    expect(find.text('Suresh Patel'), findsOneWidget);
    expect(find.text('Patel Capital Ventures'), findsOneWidget);
    expect(find.text('Meera Joshi'), findsOneWidget);
    expect(find.text('Anand Krishnan'), findsOneWidget);

    // Tap on Suresh Patel card to navigate to 8.2 ApplicantProfileScreen
    await tester.tap(find.text('Suresh Patel'));
    await tester.pumpAndSettle();

    expect(find.byType(ApplicantProfileScreen), findsOneWidget);
    expect(find.text('Applicant Profile'), findsOneWidget);

    // Pop back to Hub
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(ExternalRequestsScreen), findsOneWidget);
  });

  testWidgets('Screen 8.1: ExternalAccessRequestScreen 3-step flow works',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: ExternalAccessRequestScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Step 1: Applicant Details
    expect(find.text('Access Request'), findsOneWidget);
    expect(find.text('Applicant Details'), findsOneWidget);
    expect(find.text('Applicant Information'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);

    // Tap Continue to Step 2
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2: Purpose & Documents
    expect(find.text('Purpose & Documents'), findsOneWidget);
    expect(find.text('Access Purpose'), findsOneWidget);
    expect(find.text('Strategic Investment'), findsOneWidget);
    expect(find.text('PAN Card'), findsOneWidget);

    // Tap Continue to Step 3
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 3: Review & Submit
    expect(find.text('Review & Submit'), findsWidgets);
    expect(find.text('Submission is subject to internal review and KYC verification. Approval may take 5–10 business days.'), findsOneWidget);
    expect(find.text('Submit Request'), findsOneWidget);

    // Tap Submit Request -> Navigates to RequestStatusScreen (8.4)
    await tester.tap(find.text('Submit Request'));
    await tester.pumpAndSettle();

    expect(find.byType(RequestStatusScreen), findsOneWidget);
  });

  testWidgets('Screen 8.2: ApplicantProfileScreen renders details and actions',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: ApplicantProfileScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Applicant Profile'), findsOneWidget);
    expect(find.text('Suresh Patel'), findsWidgets);
    expect(find.text('Patel Capital Ventures'), findsWidgets);
    expect(find.text('Under Review'), findsOneWidget);
    expect(find.text('Review KYC'), findsOneWidget);
    expect(find.text('Review Request'), findsOneWidget);

    // Tap Review KYC -> opens KycReviewScreen
    await tester.tap(find.text('Review KYC'));
    await tester.pumpAndSettle();
    expect(find.byType(KycReviewScreen), findsOneWidget);
  });

  testWidgets('Screen 8.3: KycReviewScreen renders checklist and notes',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: KycReviewScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KYC Review'), findsOneWidget);
    expect(find.text('Suresh Patel'), findsOneWidget);
    expect(find.text('KYC Pending'), findsOneWidget);
    expect(find.text('PAN Card'), findsOneWidget);
    expect(find.text('ABCSP1234R — Matches NSDL records'), findsOneWidget);
    expect(find.text('Approve KYC'), findsOneWidget);
    expect(find.text('Request Resubmission'), findsOneWidget);
  });

  testWidgets('Screen 8.4: RequestStatusScreen renders timeline and checklist',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: RequestStatusScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Request Status'), findsOneWidget);
    expect(find.text('REQUEST SUBMITTED'), findsOneWidget);
    expect(find.text('EXT-2024-000142'), findsOneWidget);
    expect(find.text('Request Timeline'), findsOneWidget);
    expect(find.text('Status Checklist'), findsOneWidget);
    expect(find.text('Expected decision within 5–10 business days'), findsOneWidget);
  });

  testWidgets('Screen 8.5: ApprovalRejectionScreen handles decision flow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: ApprovalRejectionScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Review Decision'), findsOneWidget);
    expect(find.text('Request Summary'), findsOneWidget);
    expect(find.text('Approve Access'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);
    expect(find.text('Make Decision First'), findsOneWidget);

    // Tap Approve Access
    await tester.tap(find.text('Approve Access'));
    await tester.pumpAndSettle();

    expect(find.text('Confirm Approval'), findsOneWidget);

    // Tap Reject to test rejection reasons
    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();

    expect(find.text('REJECTION REASON'), findsOneWidget);
    expect(find.text('Incomplete KYC'), findsOneWidget);
    expect(find.text('Confirm Rejection'), findsOneWidget);
  });

  testWidgets('Screen 8.1: Mobile number only accepts digits up to 10 chars and saving request works',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final initialCount = ExternalRequestsScreen.requestsList.length;

    await tester.pumpWidget(
      const MaterialApp(
        home: ExternalAccessRequestScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // In Step 1, find Mobile Number field by keyboardType: TextInputType.phone
    final phoneFinder = find.byWidgetPredicate(
      (w) => w is TextField && w.keyboardType == TextInputType.phone,
    );
    expect(phoneFinder, findsOneWidget);

    final TextField phoneField = tester.widget(phoneFinder);
    expect(phoneField.inputFormatters, isNotNull);
    expect(phoneField.inputFormatters!.length, 2);

    // Test that attached formatters reject non-digits and cap at 10 digits
    var val = const TextEditingValue(text: '98765abc!@#43210999');
    for (final formatter in phoneField.inputFormatters!) {
      val = formatter.formatEditUpdate(const TextEditingValue(text: ''), val);
    }
    expect(val.text, '9876543210');

    // Enter valid 10-digit number
    await tester.enterText(phoneFinder, '9876543210');
    await tester.pumpAndSettle();
    expect(phoneField.controller?.text, '9876543210');

    // Proceed to Step 2
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Proceed to Step 3
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Review step displays Mobile label and +91 9876543210
    expect(find.text('Mobile'), findsOneWidget);
    expect(find.text('+91 9876543210'), findsOneWidget);

    // Submit Request
    await tester.tap(find.text('Submit Request'));
    await tester.pumpAndSettle();

    // Verify request is saved in ExternalRequestsScreen.requestsList
    expect(ExternalRequestsScreen.requestsList.length, initialCount + 1);
    expect(ExternalRequestsScreen.requestsList.first['phone'], '+91 9876543210');
    expect(find.byType(RequestStatusScreen), findsOneWidget);
  });
}
