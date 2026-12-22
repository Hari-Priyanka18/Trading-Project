import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:traders/screens/market_screen.dart';
import 'package:traders/screens/company_details_screen.dart';
import 'package:traders/screens/top_gainers_losers_screen.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  for (final size in [
    const Size(320, 640),
    const Size(360, 800),
    const Size(390, 844),
    const Size(412, 915),
    const Size(1080, 2400),
  ]) {
    testWidgets('MarketScreen renders perfectly with zero overflow on ${size.width}x${size.height}',
        (WidgetTester tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarketScreen(onSwitchTab: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Verify Market Performance Card (Heading Out of the Box)
      expect(find.text('Market Performance'), findsOneWidget);
      expect(find.text('1D'), findsOneWidget);
      expect(find.text('1W'), findsOneWidget);
      expect(find.text('1M'), findsOneWidget);
      expect(find.text('3M'), findsOneWidget);
      expect(find.text('1Y'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);

      // Verify company legend items
      expect(find.text('Atirath Holdings'), findsWidgets);
      expect(find.text('Atirath Traders'), findsWidgets);
      expect(find.text('Atirath Technologies'), findsWidgets);
      expect(find.text('Farm Vantara'), findsWidgets);
      expect(find.text('Goeazymart'), findsWidgets);

      // 2. Switch timeframe to 1W
      await tester.tap(find.text('1W'));
      await tester.pumpAndSettle();

      // 3. Verify Market Activity Card
      expect(find.text('Market Activity'), findsOneWidget);
      expect(find.text('Buy Orders'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('↑ +27%'), findsOneWidget);

      expect(find.text('Sell Orders'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('↑ +11%'), findsOneWidget);

      expect(find.text('Trades Executed'), findsOneWidget);
      expect(find.text('24'), findsOneWidget);
      expect(find.text('↑ +33%'), findsOneWidget);

      expect(find.text('Total Volume (Shares)'), findsOneWidget);
      expect(find.text('8,450'), findsOneWidget);
      expect(find.text('↑ +28%'), findsOneWidget);

      expect(find.text('Total Turnover (₹)'), findsOneWidget);
      expect(find.text('12,48,500'), findsOneWidget);
      expect(find.text('↑ +18%'), findsOneWidget);
    });
  }

  testWidgets('MarketScreen Movers shows Top Gainer and Top Loser, and tapping opens full screen which navigates to CompanyDetailsScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarketScreen(onSwitchTab: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Top Gainer and Top Loser exist, Top Decliner does NOT exist
    expect(find.text('Top Gainer'), findsOneWidget);
    expect(find.text('Top Loser'), findsOneWidget);
    expect(find.text('Top Decliner'), findsNothing);

    // 1. Tap Top Gainer card
    await tester.tap(find.text('Top Gainer'));
    await tester.pumpAndSettle();

    // Verify full screen TopGainersLosersScreen opened with 'Top Gainers' title
    expect(find.byType(TopGainersLosersScreen), findsOneWidget);
    expect(find.text('Top Gainers'), findsWidgets);

    // Tap a stock in the list (e.g. Atirath Holdings)
    final gainerCard = find.text('Atirath Holdings').first;
    await tester.tap(gainerCard);
    await tester.pumpAndSettle();

    // Verify CompanyDetailsScreen opened
    expect(find.byType(CompanyDetailsScreen), findsOneWidget);

    // Pop back to TopGainersLosersScreen
    Navigator.of(tester.element(find.byType(CompanyDetailsScreen))).pop();
    await tester.pumpAndSettle();

    // Pop back to MarketScreen
    Navigator.of(tester.element(find.byType(TopGainersLosersScreen))).pop();
    await tester.pumpAndSettle();

    // 2. Tap Top Loser card
    await tester.tap(find.text('Top Loser'));
    await tester.pumpAndSettle();

    // Verify full screen TopGainersLosersScreen opened with 'Top Losers' title
    expect(find.byType(TopGainersLosersScreen), findsOneWidget);
    expect(find.text('Top Losers'), findsWidgets);

    // Tap a stock in the list (e.g. Goeazymart)
    final loserCard = find.text('Goeazymart').first;
    await tester.tap(loserCard);
    await tester.pumpAndSettle();

    // Verify CompanyDetailsScreen opened for the selected loser
    expect(find.byType(CompanyDetailsScreen), findsOneWidget);
  });
}

