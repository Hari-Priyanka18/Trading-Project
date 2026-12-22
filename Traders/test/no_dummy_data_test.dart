import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/core/auth_service.dart';
import 'package:traders/models/mobile_trade_models.dart';
import 'package:traders/models/stock_model.dart';
import 'package:traders/screens/market_screen.dart';
import 'package:traders/screens/portfolio_screen.dart';
import 'package:traders/screens/return_analysis_screen.dart';
import 'package:traders/screens/top_gainers_losers_screen.dart';
import 'package:traders/services/api_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    ApiClient.instance.resetHttpClient();
    await ApiClient.instance.saveTokens(
      accessToken: 'test_mock_jwt_token',
      refreshToken: 'test_mock_refresh',
    );
  });

  tearDown(() {
    ApiClient.instance.resetHttpClient();
  });

  test('Models do not inject hardcoded company or bank defaults', () {
    final stock = Stock.fromDto(const {});
    expect(stock.symbol, isEmpty);
    expect(stock.name, isEmpty);
    expect(stock.pricePoints1D, isEmpty);

    final buyForm = MobileBuyFormData.fromJson(const {});
    expect(buyForm.symbol, isEmpty);
    expect(buyForm.companyName, isEmpty);

    final review = MobileOrderReviewData.fromJson(const {});
    expect(review.symbol, isEmpty);
    expect(review.companyName, isEmpty);
    expect(review.bankAccountMasked, isEmpty);
  });

  testWidgets('MarketScreen does not display hardcoded KPIs or fake chart when empty/unavailable',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    ApiClient.instance.setHttpClient(MockClient((request) async {
      return http.Response('{"success":false,"message":"Unavailable"}', 503);
    }));

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: MarketScreen(onSwitchTab: (_) {}))),
    );
    await tester.pumpAndSettle();

    expect(find.text('₹89,310 Cr'), findsNothing);
    expect(find.text('49,070'), findsNothing);
    expect(find.text('4/5 ↑'), findsNothing);
    expect(find.text('No market performance data available'), findsOneWidget);
  });

  testWidgets('PortfolioScreen Orders & Analytics do not fall back to MockPortfolioData or Apr-Sep dummy chart',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    ApiClient.instance.setHttpClient(MockClient((request) async {
      if (request.url.path.contains('/api/v1/portfolio/mobile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'totalPortfolioValue': 0.0,
              'formattedTotalPortfolioValue': '₹0',
              'investedCapital': 0.0,
              'formattedInvestedCapital': '₹0',
              'unrealizedPL': 0.0,
              'formattedUnrealizedPL': '₹0',
              'realizedPL': 0.0,
              'formattedRealizedPL': '₹0',
              'allocations': [],
              'holdings': [],
              'orders': [],
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('{"success":true,"data":{}}', 200);
    }));

    await tester.pumpWidget(const MaterialApp(home: PortfolioScreen(initialTab: 1)));
    await tester.pumpAndSettle();
    expect(find.text('Atirath Holdings India Limited'), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(home: PortfolioScreen(key: ValueKey('analytics'), initialTab: 3)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Apr'), findsNothing);
    expect(find.text('No performance data available'), findsOneWidget);
  });

  testWidgets('TopGainersLosersScreen and ReturnAnalysisScreen show empty states without mock data',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    ApiClient.instance.setHttpClient(MockClient((request) async {
      return http.Response(
        jsonEncode({'success': true, 'data': []}),
        200,
        headers: {'content-type': 'application/json'},
      );
    }));

    await tester.pumpWidget(const MaterialApp(home: TopGainersLosersScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Atirath Holdings'), findsNothing);

    ApiClient.instance.setHttpClient(MockClient((request) async {
      return http.Response(
        jsonEncode({'success': true, 'data': {'holdings': [], 'orders': []}}),
        200,
        headers: {'content-type': 'application/json'},
      );
    }));

    await tester.pumpWidget(const MaterialApp(home: ReturnAnalysisScreen()));
    await tester.pumpAndSettle();
    expect(find.text('No return analysis data available'), findsOneWidget);
  });

  test('AuthService.loginWithApi fails when backend rejects instead of issuing offline token', () async {
    ApiClient.instance.setHttpClient(MockClient((request) async {
      return http.Response(
        jsonEncode({'success': false, 'message': 'Invalid credentials'}),
        401,
        headers: {'content-type': 'application/json'},
      );
    }));

    final resp = await AuthService.instance.loginWithApi(
      identifier: '9876543210',
      password: 'WrongPassword',
    );
    expect(resp.success, isFalse);
    expect(resp.data?.accessToken ?? '', isEmpty);
  });
}
