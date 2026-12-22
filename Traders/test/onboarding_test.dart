import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traders/core/app_colors.dart';
import 'package:traders/screens/onboarding_screen.dart';
import 'package:traders/widgets/custom_button.dart';
import 'package:traders/widgets/footer_text.dart';

void main() {
  testWidgets('OnboardingScreen renders title in navyDark matching Platform color', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625; // 411.4 x 914.3 dp
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: OnboardingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify title text is rendered in AppColors.navyDark
    expect(find.text('Internal Share Trading Platform'), findsOneWidget);
    final textWidget = tester.widget<Text>(find.text('Internal Share Trading Platform'));
    expect(textWidget.style?.color, equals(AppColors.navyDark));
    expect(AppColors.navyDark, equals(const Color(0xFF002B66)));

    // Verify hero image ClipRRect and fill
    final clipRRectFinder = find.descendant(
      of: find.byType(PageView),
      matching: find.byType(ClipRRect),
    );
    expect(clipRRectFinder, findsWidgets);

    // Buttons and footer are present and aligned
    expect(find.byType(PrimaryPillButton), findsOneWidget);
    expect(find.byType(SecondaryPillButton), findsOneWidget);
    expect(find.byType(FooterText), findsOneWidget);

    final footerRect = tester.getRect(find.byType(FooterText));
    final screenHeight = 2400 / 2.625;
    final spaceUnderFooter = screenHeight - footerRect.bottom;
    expect(spaceUnderFooter, lessThan(16.0));
  });

  testWidgets('OnboardingScreen renders with no overflow on small screen (360x640)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.0; // 360 x 640 dp
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: OnboardingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
