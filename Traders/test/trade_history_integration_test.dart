import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/screens/trade_history_screen.dart';
import 'package:traders/services/api_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    ApiClient.instance.resetHttpClient();
    await ApiClient.instance.saveTokens(
      accessToken: 'test_token',
      refreshToken: 'test_refresh',
    );
  });

  tearDown(() {
    ApiClient.instance.resetHttpClient();
  });

  testWidgets(
      'TradeHistoryScreen loads KPIs & trades, fetches detail+timeline, and downloads CSVs via TradeHistory endpoints',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final calledUrls = <String>[];

    ApiClient.instance.setHttpClient(MockClient((request) async {
      calledUrls.add('${request.url.path}?${request.url.query}');

      // Simulate mobile endpoint returning 404 so fallback to web TradeHistory.tsx endpoints is exercised
      if (request.url.path.startsWith('/api/v1/portfolio/mobile/')) {
        return http.Response('{"success":false,"message":"Not Found"}', 404);
      }

      if (request.url.path == '/api/v1/portfolio/trade-history') {
        expect(request.url.queryParameters['size'], equals('10'));
        final page = int.tryParse(request.url.queryParameters['page'] ?? '0') ?? 0;

        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'summaryKpis': {
                'totalTradedValue': 845000.0,
                'formattedTotalTraded': '₹8.45 L',
                'totalTrades': 12,
                'executedTrades': 12,
                'realizedPnl': 142500.0,
                'formattedRealizedPnl': '+₹1.43 L',
                'realizedPnlPositive': true,
              },
              'trades': [
                {
                  'tradeId': 101,
                  'tradeNo': 'TRD-2026-0101',
                  'symbol': 'AHIL',
                  'companyName': 'Atirath Holdings Ltd',
                  'tradeType': 'BUY',
                  'quantity': 50,
                  'price': 985.50,
                  'totalAmount': 49275.0,
                  'formattedTotal': '₹49,275',
                  'tradeDate': 'Dec 08, 2026',
                  'tradeTime': '11:15 AM',
                  'status': 'Settled',
                },
              ],
              'page': page,
              'size': 10,
              'totalElements': 12,
              'totalPages': 2,
              'hasNext': page == 0,
              'hasPrevious': page > 0,
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (request.url.path == '/api/v1/portfolio/trades/101') {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'trade': {
                'tradeId': 101,
                'tradeNo': 'TRD-2026-0101',
                'symbol': 'AHIL',
                'companyName': 'Atirath Holdings Ltd',
                'tradeType': 'BUY',
                'quantity': 50,
                'price': 985.50,
                'totalAmount': 49275.0,
                'brokerage': 0.0,
                'stt': 49.28,
                'stampDuty': 7.39,
                'depositoryFee': 15.0,
                'netAmount': 49346.67,
                'settlementDate': 'Dec 10, 2026 (T+2)',
                'counterparty': 'Vikram Aditya',
                'status': 'Settled',
              },
              'timeline': [
                {
                  'title': 'Order Executed',
                  'description': 'Matched on Internal Order Book',
                  'timestamp': '11:15 AM',
                  'status': 'COMPLETED',
                },
                {
                  'title': 'Escrow Settled',
                  'description': 'Shares transferred to Demat',
                  'timestamp': '11:20 AM',
                  'status': 'COMPLETED',
                },
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }

      if (request.url.path == '/api/v1/portfolio/download/trade-history') {
        return http.Response(
          'TradeNo,Symbol,Type,Qty,Price\nTRD-2026-0101,AHIL,BUY,50,985.50\n',
          200,
          headers: {'content-type': 'text/csv'},
        );
      }

      if (request.url.path == '/api/v1/portfolio/download/trade-receipt/101') {
        return http.Response(
          'Receipt,TradeNo,Amount\nRCT-101,TRD-2026-0101,49346.67\n',
          200,
          headers: {'content-type': 'text/csv'},
        );
      }

      return http.Response('{"success":false,"message":"Not Found"}', 404);
    }));

    await tester.pumpWidget(const MaterialApp(home: TradeHistoryScreen()));
    await tester.pumpAndSettle();

    // 1. Verify KPIs & Trade row from /api/v1/portfolio/trade-history
    expect(find.text('₹8.45 L'), findsOneWidget);
    expect(find.text('12 Trades'), findsOneWidget);
    expect(find.text('+₹1.43 L'), findsOneWidget);
    expect(find.text('TRD-2026-0101'), findsOneWidget);
    expect(find.text('Page 1 of 2 · 12 trades'), findsOneWidget);

    // 2. Tap Export Trade History CSV
    await tester.tap(find.byTooltip('Download Trade History CSV'));
    await tester.pumpAndSettle();
    expect(
      calledUrls.any((u) => u.startsWith('/api/v1/portfolio/download/trade-history')),
      isTrue,
    );
    expect(find.textContaining('trade_history.csv'), findsOneWidget);

    // 3. Tap trade card to open Single Trade Details & Timeline
    await tester.tap(find.text('TRD-2026-0101'));
    await tester.pumpAndSettle();

    expect(find.text('Trade Details & Timeline'), findsOneWidget);
    expect(find.text('Trade Timeline'), findsOneWidget);
    expect(find.text('Order Executed'), findsOneWidget);
    expect(find.text('Escrow Settled'), findsOneWidget);
    expect(find.text('Counterparty: Vikram Aditya'), findsOneWidget);

    // 4. Tap Download Contract & Trade Receipt
    await tester.tap(find.text('Download Contract'));
    await tester.pumpAndSettle();
    expect(
      calledUrls.any((u) => u.startsWith('/api/v1/portfolio/download/trade-receipt/101')),
      isTrue,
    );
    expect(find.textContaining('contract_TRD-2026-0101.csv'), findsOneWidget);
  });
}
