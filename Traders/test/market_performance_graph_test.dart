import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/screens/market_screen.dart';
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

  testWidgets(
      'MarketScreen fetches Market Performance graph per timeframe and renders Line, Candlestick, and Bar Graph without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final requestedIntervals = <String>[];

    ApiClient.instance.setHttpClient(MockClient((request) async {
      final path = request.url.path;
      if (path.contains('/api/v1/market/mobile/overview')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'totalMarketCapCr': 5000.0,
              'formattedTotalMarketCap': '₹5,000 Cr',
              'todayVolumeShares': 35000,
              'formattedTodayVolume': '35,000',
              'advancesCount': 3,
              'declinesCount': 0,
              'marketSentiment': '3/3 ↑',
              'performanceXLabels': ['9:30', '11:00', '12:30', '2:00', '3:30'],
              'performanceSeries': {
                'CS Interio': [500.0, 502.0, 504.0, 503.0, 505.0],
              },
              'companies': [
                {
                  'companyId': 1,
                  'symbol': 'CSI',
                  'shortCode': 'CSI',
                  'name': 'CS Interio',
                  'sector': 'Interiors',
                  'price': 500.0,
                  'change': 4.0,
                  'changePercent': 0.81,
                  'isGainer': true,
                  'volume': 35000,
                },
                {
                  'companyId': 2,
                  'symbol': 'FVT',
                  'shortCode': 'FVT',
                  'name': 'Farm Vantara Technologies',
                  'sector': 'AgriTech',
                  'price': 500.0,
                  'change': 4.0,
                  'changePercent': 0.81,
                  'isGainer': true,
                  'volume': 35000,
                },
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (path.contains('/price-history')) {
        final interval = request.url.queryParameters['interval'] ?? '1D';
        requestedIntervals.add(interval);

        // Return 40 dense points to stress-test horizontal bar/candle/label overflow on 320px width
        final candles = List.generate(40, (i) {
          final time = DateTime(2026, 11, 1, 9, 0).add(Duration(days: i));
          final close = 500.0 + (i * 2.5);
          return {
            'priceTime': time.toIso8601String(),
            'openPrice': close - 1.5,
            'highPrice': close + 2.0,
            'lowPrice': close - 2.5,
            'closePrice': close,
            'volumeShares': 1000 + i * 50,
          };
        });

        return http.Response(
          jsonEncode({'success': true, 'message': 'OK', 'data': candles}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (path.contains('/api/v1/market/mobile/trades/recent')) {
        return http.Response(
          jsonEncode({'success': true, 'message': 'OK', 'data': []}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('{"success":false,"message":"Not Found"}', 404);
    }));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarketScreen(onSwitchTab: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Market Performance'), findsOneWidget);
    expect(requestedIntervals, contains('1D'));

    // Switch to 1M timeframe -> fetches 1M price history
    await tester.tap(find.text('1M'));
    await tester.pumpAndSettle();
    expect(requestedIntervals, contains('1M'));

    // Switch to All timeframe -> fetches ALL price history
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(requestedIntervals, contains('ALL'));

    // Exercise Candlestick, Bar Graph, and Line modes on narrow 320px width without overflow
    await tester.tap(find.byTooltip('Candlestick'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bar Graph'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Line'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
