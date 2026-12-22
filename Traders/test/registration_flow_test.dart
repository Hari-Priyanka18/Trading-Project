import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/models/registration_data.dart';
import 'package:traders/screens/registration/registration_flow_screen.dart';
import 'package:traders/screens/registration/steps/reg_step1_basic_details.dart';
import 'package:traders/screens/registration/steps/reg_step2_verification.dart';
import 'package:traders/screens/registration/steps/reg_step3_kyc.dart';
import 'package:traders/screens/registration/steps/reg_step3_preview.dart';
import 'package:traders/screens/registration/steps/reg_step4_complete.dart';
import 'package:traders/screens/registration/steps/step0_welcome.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('RegistrationFlowScreen navigates Welcome -> Basic Details -> Verification',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: RegistrationFlowScreen(),
      ),
    );

    // Step 0: Welcome
    expect(find.byType(Step0Welcome), findsOneWidget);
    expect(find.text("Let's create your account"), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Step 1 of 4: Basic Details
    expect(find.byType(RegStep1BasicDetails), findsOneWidget);
    expect(find.text('Create Your Account'), findsOneWidget);
    expect(find.text('Individual'), findsOneWidget);
    expect(find.text('Corporate'), findsOneWidget);
    expect(find.text('Enter your full name'), findsOneWidget);
    expect(find.text('Enter your company name'), findsOneWidget);
    expect(find.text('Select Gender'), findsOneWidget);
    expect(find.text('Nationality', findRichText: true), findsNothing);
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter 10-digit mobile number'), findsOneWidget);
    expect(find.text('Enter your full address'), findsOneWidget);
    expect(find.text('Create a strong password'), findsOneWidget);
    expect(find.text('Retype your password'), findsOneWidget);
    expect(find.text('Enter referral code (optional)'), findsOneWidget);

    // Validation on empty Continue
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your company name'), findsOneWidget);
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your mobile number'), findsOneWidget);
    expect(find.text('Please enter your full address'), findsOneWidget);
    expect(find.text('Please create a password'), findsOneWidget);
    expect(find.text('Please retype your password'), findsOneWidget);
    expect(
      find.text('Please agree to the Terms & Conditions and Privacy Policy'),
      findsOneWidget,
    );

    // Fill valid Step 1 details
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your full name'),
      'Hari Kumar',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your company name'),
      'Atirath Ventures',
    );
    await tester.tap(find.text('Select Gender'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Male').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'hari@gmail.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter 10-digit mobile number'),
      '9123456789',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your full address'),
      'Hyderabad, Telangana',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Create a strong password'),
      'StrongPass@1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Retype your password'),
      'StrongPass@1',
    );

    final checkbox = find.byType(Checkbox);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2 of 4: Verification
    expect(find.byType(RegStep2Verification), findsOneWidget);
    expect(find.text('Step 2 of 4'), findsOneWidget);
    expect(find.text('Verification'), findsWidgets);
    expect(find.text('Mobile Number'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Verification Progress'), findsOneWidget);
    expect(find.text('Mobile Pending'), findsOneWidget);
    expect(find.text('Email Pending'), findsOneWidget);
    expect(find.text('Continue to KYC'), findsOneWidget);
  });

  testWidgets('RegStep3Kyc renders all sections without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final data = RegistrationData(fullName: 'Hari Kumar');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: RegStep3Kyc(
              data: data,
              onPrevious: () {},
              onSubmit: () async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KYC Verification'), findsOneWidget);
    expect(find.text('Live Photo *', findRichText: true), findsOneWidget);
    expect(find.text('Take a Selfie *', findRichText: true), findsOneWidget);
    expect(find.text('Open Camera'), findsOneWidget);
    expect(find.text('Upload Photo'), findsOneWidget);
    expect(find.text('Identity Details'), findsOneWidget);
    expect(find.text('Bank Details'), findsOneWidget);
    expect(find.text('Address & Documents'), findsOneWidget);
    expect(find.text('Preview Application'), findsOneWidget);
    expect(find.text('DD/MM/YYYY'), findsOneWidget);

    // Full Name (as per PAN) and Account Holder Name must NOT be pre-filled from Basic Details
    final panNameField = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Enter full name as per PAN'),
    );
    expect(panNameField.controller?.text, isEmpty);
    final holderNameField = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Enter Name as per Bank'),
    );
    expect(holderNameField.controller?.text, isEmpty);

    // Enter an under-18 DOB in DD/MM/YYYY format and tap Preview Application
    await tester.enterText(
      find.widgetWithText(TextFormField, 'DD/MM/YYYY'),
      '01/01/2015',
    );
    await tester.ensureVisible(find.text('Preview Application'));
    await tester.tap(find.text('Preview Application'));
    await tester.pumpAndSettle();

    // Selfie is mandatory & under-18 DOB is rejected
    expect(find.text('Please take a selfie or upload your live photo'), findsOneWidget);
    expect(
      find.text('You must be at least 18 years old to complete KYC'),
      findsOneWidget,
    );
  });

  testWidgets('RegStep4Complete renders success and timeline without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final data = RegistrationData(fullName: 'Hari Kumar');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: RegStep4Complete(
              data: data,
              onGoToDashboard: () {},
              onViewApplicationStatus: () {},
              onSignIn: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Account Created Successfully!'), findsOneWidget);
    expect(find.text('KYC Under Review'), findsOneWidget);
    expect(find.text('Submitted'), findsOneWidget);
    expect(find.text('Under Review'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Go to Dashboard'), findsOneWidget);
    expect(find.text('View Application Status'), findsOneWidget);
  });

  testWidgets('RegStep1BasicDetails shows Corporate fields when Corporate is selected',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final data = RegistrationData();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: RegStep1BasicDetails(
              data: data,
              onContinue: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Corporate card
    await tester.tap(find.text('Corporate'));
    await tester.pumpAndSettle();

    expect(find.text('Enter company name'), findsOneWidget);
    expect(find.text('Enter industry'), findsOneWidget);
    expect(find.text('Password *', findRichText: true), findsOneWidget);
    expect(find.text('Create Password', findRichText: true), findsNothing);
    expect(find.text('Enter 21-character CIN'), findsOneWidget);
    expect(find.text('Incorporation Date', findRichText: true), findsOneWidget);
    expect(find.text('dd-mm-yyyy'), findsOneWidget);
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter 10-digit mobile number'), findsOneWidget);
    expect(find.text('Enter your full address'), findsOneWidget);
    expect(find.text('Create a strong password'), findsOneWidget);
    expect(find.text('Retype your password'), findsOneWidget);
    expect(find.text('Gender'), findsNothing);
    expect(find.text('Referral Code (Optional)'), findsNothing);
  });

  testWidgets('RegStep3Preview renders all entered details without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final data = RegistrationData(
      accountType: 'INDIVIDUAL',
      fullName: 'Koku Sharma',
      companyName: 'Atirath Ventures',
      gender: 'Male',
      emailAddress: 'koku@gmail.com',
      mobileNumber: '7542654564',
      isMobileVerified: true,
      isEmailVerified: true,
      panFullName: 'Koku',
      dateOfBirth: '20/06/2000',
      panNumber: 'ABCDE1234G',
      aadhaarNumber: '584654376538',
      bankName: 'SBI Bank',
      branchName: 'Hyderabad',
      accountHolderName: 'Koku',
      accountNumber: '53653563653896',
      ifscCode: 'SBIN0001234',
      profilePhotoPath: '/tmp/selfie.jpg',
      addressProofName: 'addr.jpg',
      identityProofName: 'pan.jpg',
      bankProofName: 'cheque.jpg',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: RegStep3Preview(
              data: data,
              onPrevious: () {},
              onEditBasicDetails: () {},
              onEditKycDetails: () {},
              onSubmitApplication: () async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Application Preview'), findsOneWidget);
    expect(find.text('Basic Details'), findsWidgets);
    expect(find.text('Koku Sharma'), findsOneWidget);
    expect(find.text('Verification'), findsWidgets);
    expect(find.text('Identity Details'), findsOneWidget);
    expect(find.text('ABCDE1234G'), findsOneWidget);
    expect(find.text('Bank Details'), findsOneWidget);
    expect(find.text('SBIN0001234'), findsOneWidget);
    expect(find.text('Uploaded Documents'), findsOneWidget);
    expect(find.text('Live Photo (Selfie)'), findsOneWidget);
    expect(find.text('Submit Application'), findsOneWidget);
  });

  testWidgets('RegStep1BasicDetails rejects already existing email and mobile',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final data = RegistrationData();
    bool continued = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: RegStep1BasicDetails(
              data: data,
              onContinue: () => continued = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'sairam@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter 10-digit mobile number'),
      '9876543210',
    );
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(continued, isFalse);
    expect(find.text('This email address is already registered'), findsOneWidget);
    expect(find.text('This mobile number is already registered'), findsOneWidget);
  });

  testWidgets('Individual email requires .com while Corporate accepts .co',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final data = RegistrationData();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: RegStep1BasicDetails(
              data: data,
              onContinue: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Individual rejects .co
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'user@company.co',
    );
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Individual email must end with .com'), findsOneWidget);

    // Corporate starts fresh and accepts .co
    await tester.ensureVisible(find.text('Corporate'));
    await tester.tap(find.text('Corporate'));
    await tester.pumpAndSettle();
    final corpEmailField = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Enter your email address'),
    );
    expect(corpEmailField.controller?.text, isEmpty);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'user@company.co',
    );
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Individual email must end with .com'), findsNothing);

    // Corporate accepts .com and .in, rejects other extensions like .org
    for (final validEmail in ['info@company.com', 'info@company.in']) {
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter your email address'),
        validEmail,
      );
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(
        find.text('Corporate email must end with .com, .co, or .in'),
        findsNothing,
      );
    }

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'info@company.org',
    );
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(
      find.text('Corporate email must end with .com, .co, or .in'),
      findsOneWidget,
    );
  });
}
