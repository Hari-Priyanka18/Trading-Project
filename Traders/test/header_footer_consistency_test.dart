import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:traders/screens/main_navigation_shell.dart';
import 'package:traders/screens/market_screen.dart';
import 'package:traders/screens/trade_screen.dart';
import 'package:traders/screens/portfolio_screen.dart';
import 'package:traders/screens/more_screen.dart';
import 'package:traders/widgets/app_header_bar.dart';
import 'package:traders/widgets/app_bottom_nav_bar.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Markets, Trade, Portfolio, and More screens render exact same Header and Footer',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // Verify MainNavigationShell renders AppHeaderBar & AppBottomNavBar across all tabs
    for (int i = 0; i < 5; i++) {
      await tester.pumpWidget(
        MaterialApp(home: MainNavigationShell(initialIndex: i)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppHeaderBar), findsOneWidget);
      expect(find.byType(AppBottomNavBar), findsOneWidget);
    }
  });
}
