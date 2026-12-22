import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/services/api_client.dart';
import 'package:traders/screens/portfolio_screen.dart';
import 'package:traders/screens/portfolio_overview_screen.dart';
import 'package:traders/screens/my_holdings_screen.dart';
import 'package:traders/screens/trade_history_screen.dart';
import 'package:traders/screens/transaction_statement_screen.dart';
import 'package:traders/screens/ownership_statement_screen.dart';
import 'package:traders/screens/recent_activities_screen.dart';
import 'package:traders/widgets/app_header_bar.dart';
import 'package:traders/widgets/app_bottom_nav_bar.dart';

void main() {
  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    ApiClient.instance.resetHttpClient();
    await ApiClient.instance.saveTokens(
      accessToken: 'test_token',
      refreshToken: 'test_refresh',
    );
    ApiClient.instance.setHttpClient(MockClient((request) async {
      if (request.url.path.contains('/api/v1/portfolio/mobile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'totalPortfolioValue': 4825000.0,
              'formattedTotalPortfolioValue': '₹48.25 L',
              'investedCapital': 4250000.0,
              'formattedInvestedCapital': '₹42.50 L',
              'unrealizedPL': 574750.0,
              'formattedUnrealizedPL': '+₹5.74 L',
              'unrealizedPLPct': 13.52,
              'realizedPL': 120500.0,
              'formattedRealizedPL': '+₹1.20 L',
              'realizedPLPct': 2.83,
              'todayChange': 32450.0,
              'todayChangePct': 0.68,
              'totalGainLossPositive': true,
              'allocations': [
                {
                  'companyId': 1,
                  'label': 'AHIL',
                  'name': 'Atirath Holdings Ltd',
                  'pct': 38.0,
                  'colorHex': '#1E40AF',
                  'value': 1833500.0,
                  'formattedValue': '₹18.33 L',
                },
                {
                  'companyId': 2,
                  'label': 'AFC',
                  'name': 'Atirath Finance Corp',
                  'pct': 26.0,
                  'colorHex': '#3B82F6',
                  'value': 1254500.0,
                  'formattedValue': '₹12.54 L',
                },
              ],
              'holdings': [
                {
                  'companyId': 1,
                  'code': 'AIL',
                  'symbol': 'AIL',
                  'name': 'Atirath Industries Ltd',
                  'shares': 850,
                  'available': 800,
                  'locked': 50,
                  'avgPrice': 2750.00,
                  'currentPrice': 2847.50,
                  'invested': 2337500.0,
                  'currentValue': 2420375.0,
                  'pl': 82875.0,
                  'plPct': 3.55,
                  'ownershipPct': '0.042%',
                  'isPositive': true,
                  'chartData': [2750.0, 2780.0, 2820.0, 2847.5],
                },
                {
                  'companyId': 2,
                  'code': 'AFC',
                  'symbol': 'AFC',
                  'name': 'Atirath Finance Corp',
                  'shares': 1130,
                  'available': 1130,
                  'locked': 0,
                  'avgPrice': 1150.00,
                  'currentPrice': 1194.42,
                  'invested': 1299500.0,
                  'currentValue': 1349700.0,
                  'pl': 50200.0,
                  'plPct': 3.86,
                  'ownershipPct': '0.028%',
                  'isPositive': true,
                  'chartData': [1150.0, 1170.0, 1194.42],
                },
                {
                  'companyId': 3,
                  'code': 'ATL',
                  'symbol': 'ATL',
                  'name': 'Atirath Technology',
                  'shares': 500,
                  'available': 500,
                  'locked': 0,
                  'avgPrice': 600.00,
                  'currentPrice': 650.00,
                  'invested': 300000.0,
                  'currentValue': 325000.0,
                  'pl': 25000.0,
                  'plPct': 8.33,
                  'ownershipPct': '0.015%',
                  'isPositive': true,
                  'chartData': [600.0, 620.0, 650.0],
                },
                {
                  'companyId': 4,
                  'code': 'ALG',
                  'symbol': 'ALG',
                  'name': 'Atirath Logistics',
                  'shares': 400,
                  'available': 400,
                  'locked': 0,
                  'avgPrice': 450.00,
                  'currentPrice': 480.00,
                  'invested': 180000.0,
                  'currentValue': 192000.0,
                  'pl': 12000.0,
                  'plPct': 6.67,
                  'ownershipPct': '0.010%',
                  'isPositive': true,
                  'chartData': [450.0, 460.0, 480.0],
                },
              ],
              'orders': [],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path.contains('/api/v1/transactions/mobile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'totalCount': 2,
              'transactions': [
                {
                  'id': 'TXN-2024-9812',
                  'type': 'buy',
                  'company': 'AIL',
                  'companyName': 'Atirath Industries Ltd',
                  'shares': 50,
                  'price': 2820.0,
                  'total': 141000.0,
                  'formattedTotal': '₹1.41 L',
                  'date': 'Sep 25, 2026',
                  'status': 'completed',
                  'isBuy': true,
                },
                {
                  'id': 'TRD-2024-001842',
                  'type': 'buy',
                  'company': 'AFC',
                  'companyName': 'Atirath Finance Corp',
                  'shares': 30,
                  'price': 1180.0,
                  'total': 35400.0,
                  'formattedTotal': '₹35.4 K',
                  'date': 'Sep 24, 2026',
                  'status': 'completed',
                  'isBuy': true,
                },
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('{"success":false,"message":"Not Found"}', 404);
    }));
  });

  testWidgets('PortfolioScreen renders overview and navigates to separate screens', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: PortfolioScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Title & Hero
    expect(find.text('My Portfolio'), findsOneWidget);
    expect(find.text('₹48.25 L'), findsWidgets);
    expect(find.byType(AppHeaderBar), findsOneWidget);
    expect(find.byType(AppBottomNavBar), findsOneWidget);

    // Verify Standard Figma 7.1 Tabs
    expect(find.widgetWithText(FilterChip, 'Overview'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Orders'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Positions'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Analytics'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'P&L Report'), findsOneWidget);

    // Verify Snapshot Sections in Overview
    expect(find.text('Company Allocation'), findsOneWidget);
    expect(find.text('Holdings Snapshot'), findsOneWidget);
    expect(find.text('Recent Trades'), findsOneWidget);
    expect(find.text('Top Gainers & Top Losers'), findsOneWidget);
    expect(find.text('View All →'), findsWidgets);
    expect(find.text('Top Gainer'), findsOneWidget);
    expect(find.text('Top Loser'), findsOneWidget);
    expect(find.text('Demat & Ledger'), findsOneWidget);
    expect(find.widgetWithText(InkWell, 'Recent Activities'), findsOneWidget);

    // 1. Test Navigation to MyHoldingsScreen via Sub-Nav shortcut
    final holdingsShortcut = find.widgetWithText(InkWell, 'Holdings').first;
    await tester.tap(holdingsShortcut);
    await tester.pumpAndSettle();

    expect(find.byType(MyHoldingsScreen), findsOneWidget);
    expect(find.text('Holdings'), findsWidgets);

    // Tap Back to return to PortfolioScreen
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(PortfolioScreen), findsOneWidget);

    // 2. Test Navigation to TradeHistoryScreen via Sub-Nav shortcut
    final tradesShortcut = find.widgetWithText(InkWell, 'Trades').first;
    await tester.tap(tradesShortcut);
    await tester.pumpAndSettle();

    expect(find.byType(TradeHistoryScreen), findsOneWidget);
    expect(find.text('Trade History'), findsOneWidget);

    // Tap Back to return to PortfolioScreen
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(PortfolioScreen), findsOneWidget);

    // 3. Test Navigation via Statements Sub-Nav shortcut (Opens Popup)
    final statementsShortcut = find.widgetWithText(InkWell, 'Statements').first;
    await tester.tap(statementsShortcut);
    await tester.pumpAndSettle();

    // Verify Popup Bottom Sheet opened with both statement options
    expect(find.text('Select the audited statement you want to view'), findsOneWidget);
    expect(find.text('Ownership Statement'), findsOneWidget);
    expect(find.text('Transaction Statement'), findsOneWidget);

    // 3a. Tap Ownership Statement option
    await tester.tap(find.text('Ownership Statement'));
    await tester.pumpAndSettle();

    expect(find.byType(OwnershipStatementScreen), findsOneWidget);
    expect(find.text('Ownership Statement'), findsOneWidget);

    // Tap Back to return to PortfolioScreen
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(PortfolioScreen), findsOneWidget);

    // 3b. Tap Statements again and select Transaction Statement option
    await tester.tap(statementsShortcut);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Transaction Statement'));
    await tester.pumpAndSettle();

    expect(find.byType(TransactionStatementScreen), findsOneWidget);
    expect(find.text('Transaction Statement'), findsWidgets);

    // Tap Back to return to PortfolioScreen
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(PortfolioScreen), findsOneWidget);

    // 4. Test Navigation to RecentActivitiesScreen via Sub-Nav shortcut
    final activitiesShortcut = find.widgetWithText(InkWell, 'Recent Activities').first;
    await tester.tap(activitiesShortcut);
    await tester.pumpAndSettle();

    expect(find.byType(RecentActivitiesScreen), findsOneWidget);
    expect(find.text('Recent Activities'), findsWidgets);
    expect(find.text('Recent Portfolio Activity'), findsOneWidget);
    expect(find.text('Shares Received'), findsWidgets);
    expect(find.text('1,000 shares - Atirath Holdings'), findsOneWidget);

    // Tap Back to return to PortfolioScreen
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(PortfolioScreen), findsOneWidget);
  });

  testWidgets('RecentActivitiesScreen renders standalone matching recent activity card spec', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: RecentActivitiesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify AppBar & Card Title
    expect(find.text('Recent Activities'), findsWidgets);
    expect(find.text('Recent Portfolio Activity'), findsOneWidget);
    expect(find.text('View All'), findsOneWidget);

    // Verify all items from the user image format with app data
    expect(find.text('Shares Received'), findsWidgets);
    expect(find.text('1,000 shares - Atirath Holdings'), findsOneWidget);
    expect(find.text('Shares Locked'), findsWidgets);
    expect(find.text('500 shares - Farm Vantara'), findsOneWidget);
    expect(find.text('Shares Transferred'), findsWidgets);
    expect(find.text('1,200 shares - Atirath Technologies'), findsOneWidget);
    expect(find.text('Settlement Completed'), findsWidgets);
    expect(find.text('Trade ID: TRD250918004'), findsOneWidget);
    expect(find.text('Payment Released'), findsWidgets);
    expect(find.text('₹ 2,42,000 to Seller'), findsOneWidget);
  });

  testWidgets('MyHoldingsScreen renders standalone matching Figma 7.2 spec', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: MyHoldingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify AppBar Title
    expect(find.text('Holdings'), findsOneWidget);

    // Verify Company Codes & Names (Figma 7.2)
    expect(find.text('AIL'), findsOneWidget);
    expect(find.text('Atirath Industries Ltd'), findsOneWidget);
    expect(find.text('AFC'), findsOneWidget);
    expect(find.text('Atirath Finance Corp'), findsOneWidget);
    expect(find.text('ATL'), findsOneWidget);
    expect(find.text('Atirath Technology'), findsOneWidget);
    expect(find.text('ALG'), findsOneWidget);
    expect(find.text('Atirath Logistics'), findsOneWidget);

    // Verify 5-Column Grid Headers
    expect(find.text('QTY'), findsNWidgets(4));
    expect(find.text('AVG'), findsNWidgets(4));
    expect(find.text('LTP'), findsNWidgets(4));
    expect(find.text('AVAIL.'), findsNWidgets(4));
    expect(find.text('OWN%'), findsNWidgets(4));

    // Verify Financial Values & Sparklines
    expect(find.text('₹24,20,375'), findsOneWidget);
    expect(find.text('₹13,49,700'), findsOneWidget);
    expect(find.byType(SparklineMiniChart), findsNWidgets(4));
  });

  testWidgets('TradeHistoryScreen renders standalone with KPI and Contract Note', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: TradeHistoryScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Trade History'), findsOneWidget);
    expect(find.text('Executed Demat Orders & Trades'), findsOneWidget);
    expect(find.text('TRD-2024-001842'), findsOneWidget);

    // Tap on first trade card to open Contract Note Bottom Sheet
    await tester.tap(find.text('TRD-2024-001842'));
    await tester.pumpAndSettle();

    expect(find.text('Contract Note & Trade Slip'), findsOneWidget);
    expect(find.text('Download Contract Note (PDF)'), findsOneWidget);
  });

  testWidgets('TransactionStatementScreen renders standalone matching Figma 7.9 spec', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: TransactionStatementScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Title (Figma 7.9)
    expect(find.text('Transaction Statement'), findsWidgets);

    // Verify Duration Filters
    expect(find.text('Last 30 Days'), findsOneWidget);
    expect(find.text('Last 3 Months'), findsOneWidget);
    expect(find.text('FY 2026-27'), findsOneWidget);

    // Verify Type Filters
    expect(find.text('All Types'), findsOneWidget);
    expect(find.text('Buy'), findsOneWidget);
    expect(find.text('Sell'), findsOneWidget);
    expect(find.text('Transfer'), findsOneWidget);
    expect(find.text('Settlement'), findsOneWidget);

    // Verify Count & Action
    expect(find.text('2 transactions'), findsOneWidget);
    expect(find.text('Download'), findsOneWidget);

    // Verify Figma 7.9 Transactions (ge)
    expect(find.text('TXN-2024-9812 · Sep 25, 2026'), findsOneWidget);
    expect(find.text('₹1.41 L'), findsOneWidget);

    // Tap on first transaction to open Transaction Details Modal Bottom Sheet
    await tester.tap(find.text('TXN-2024-9812 · Sep 25, 2026'));
    await tester.pumpAndSettle();

    expect(find.text('BUY AIL'), findsOneWidget);
    expect(find.text('Download Transaction Slip (PDF)'), findsOneWidget);
  });

  testWidgets('OwnershipStatementScreen renders standalone matching Figma 7.8 spec', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: OwnershipStatementScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Title (Figma 7.8)
    expect(find.text('Ownership Statement'), findsOneWidget);

    // Verify Top Info Banner (Figma 7.8)
    expect(find.text('Depository Participant: IN-DP-882109'), findsOneWidget);
    expect(find.text('Audited Closing: ₹48.25 L · 4 Holdings'), findsOneWidget);
    expect(find.byIcon(Icons.download_rounded), findsOneWidget);

    // Verify 4 Group Companies (Figma 7.8)
    expect(find.text('Atirath Industries Ltd'), findsOneWidget);
    expect(find.text('AIL'), findsOneWidget);
    expect(find.text('0.8500%'), findsOneWidget);

    expect(find.text('Atirath Finance Corp'), findsOneWidget);
    expect(find.text('AFC'), findsOneWidget);
    expect(find.text('1.1300%'), findsOneWidget);

    expect(find.text('Atirath Technology'), findsOneWidget);
    expect(find.text('ATL'), findsOneWidget);
    expect(find.text('0.5000%'), findsOneWidget);

    expect(find.text('Atirath Logistics'), findsOneWidget);
    expect(find.text('ALG'), findsOneWidget);
    expect(find.text('0.4000%'), findsOneWidget);

    // Verify 3-Column Grid Headers
    expect(find.text('TOTAL SHARES'), findsNWidgets(4));
    expect(find.text('AVAILABLE'), findsNWidgets(4));
    expect(find.text('IN ESCROW'), findsNWidgets(4));
    expect(find.text('850 sh'), findsOneWidget);
    expect(find.text('800 sh'), findsOneWidget);
    expect(find.text('50 sh'), findsOneWidget);
  });

  testWidgets('PortfolioOverviewScreen displays Portfolio Overview donut and Portfolio Performance chart with Candlestick, Line, and Bar modes', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const MaterialApp(
        home: PortfolioOverviewScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Donut title changed to Portfolio Overview (AppBar + Card header)
    expect(find.text('Portfolio Overview'), findsNWidgets(2));
    expect(find.text('Portfolio Allocation'), findsNothing);
    expect(find.text('Company Allocation'), findsNothing);

    // Verify Performance Chart Name changed to Portfolio Performance
    expect(find.text('Portfolio Performance'), findsOneWidget);
    expect(find.text('6-Month Performance'), findsNothing);

    // Verify 3 mode switch icons for candlestick, lines, bargraph
    expect(find.byIcon(Icons.candlestick_chart_rounded), findsOneWidget);
    expect(find.byIcon(Icons.show_chart_rounded), findsOneWidget);
    expect(find.byIcon(Icons.bar_chart_rounded), findsOneWidget);

    // Switch to Candlestick mode
    await tester.tap(find.byIcon(Icons.candlestick_chart_rounded));
    await tester.pumpAndSettle();

    // Switch to Bar Graph mode
    await tester.tap(find.byIcon(Icons.bar_chart_rounded));
    await tester.pumpAndSettle();

    // Switch to Line mode
    await tester.tap(find.byIcon(Icons.show_chart_rounded));
    await tester.pumpAndSettle();
  });
}
