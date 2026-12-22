import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:traders/widgets/charts/interactive_stock_chart.dart';
import 'package:traders/screens/market_chart_screen.dart';
import 'package:traders/screens/market_screen.dart';
import 'package:traders/screens/portfolio_screen.dart';
import 'package:traders/screens/portfolio_overview_screen.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('InteractiveStockChart provides Candlestick, Line, and Bar Graph variations', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: InteractiveStockChart(
            dataPoints: [940.0, 945.0, 938.0, 950.0, 955.0],
            isPositive: true,
            currentPrice: 955.0,
            change: 15.0,
            changePercent: 1.6,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Candlestick'), findsOneWidget);
    expect(find.byTooltip('Line'), findsOneWidget);
    expect(find.byTooltip('Bar Graph'), findsOneWidget);

    // Switch to Candlestick
    await tester.tap(find.byTooltip('Candlestick'));
    await tester.pumpAndSettle();

    // Switch to Bar Graph
    await tester.tap(find.byTooltip('Bar Graph'));
    await tester.pumpAndSettle();

    // Switch back to Line
    await tester.tap(find.byTooltip('Line'));
    await tester.pumpAndSettle();
  });

  testWidgets('MarketChartScreen provides Candlestick, Line, and Bar Graph variations', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MarketChartScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Candlestick'), findsOneWidget);
    expect(find.byTooltip('Line'), findsOneWidget);
    expect(find.byTooltip('Bar Graph'), findsOneWidget);

    // Tap Candlestick
    await tester.tap(find.byTooltip('Candlestick'));
    await tester.pumpAndSettle();

    // Tap Bar Graph
    await tester.tap(find.byTooltip('Bar Graph'));
    await tester.pumpAndSettle();

    // Tap Line
    await tester.tap(find.byTooltip('Line'));
    await tester.pumpAndSettle();
  });

  testWidgets('MarketScreen Market Performance provides Candlestick, Line, and Bar Graph variations', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarketScreen(onSwitchTab: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Candlestick'), findsOneWidget);
    expect(find.byTooltip('Line'), findsOneWidget);
    expect(find.byTooltip('Bar Graph'), findsOneWidget);

    // Switch variations
    await tester.tap(find.byTooltip('Candlestick'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bar Graph'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Line'));
    await tester.pumpAndSettle();
  });

  testWidgets('PortfolioScreen Analytics provides Candlestick, Line, and Bar Graph variations', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: PortfolioScreen(initialTab: 3), // Analytics tab index
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Candlestick'), findsOneWidget);
    expect(find.byTooltip('Line'), findsOneWidget);
    expect(find.byTooltip('Bar Graph'), findsOneWidget);

    // Switch modes
    await tester.tap(find.byTooltip('Candlestick'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bar Graph'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Line'));
    await tester.pumpAndSettle();
  });

  testWidgets('PortfolioOverviewScreen provides Candlestick, Line, and Bar Graph variations', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PortfolioOverviewScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Candlestick'), findsOneWidget);
    expect(find.byTooltip('Lines'), findsOneWidget);
    expect(find.byTooltip('Bar Graph'), findsOneWidget);

    // Switch modes
    await tester.tap(find.byTooltip('Candlestick'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bar Graph'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Lines'));
    await tester.pumpAndSettle();
  });
}
