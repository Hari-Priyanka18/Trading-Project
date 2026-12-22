import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/services/api_client.dart';
import 'package:traders/screens/escrow_screen.dart';
import 'package:traders/screens/my_holdings_screen.dart';
import 'package:traders/screens/negotiation_screen.dart';
import 'package:traders/screens/notification_center_screen.dart';
import 'package:traders/screens/order_details_screen.dart';
import 'package:traders/screens/profile_subscreens.dart';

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
      if (request.url.path.contains('/api/v1/notifications/mobile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'totalCount': 5,
              'unreadCount': 3,
              'tradeCount': 1,
              'systemCount': 1,
              'notifications': [
                {
                  'id': 1,
                  'type': 'trade',
                  'title': 'Order Executed',
                  'body': 'Buy order for 50 AIL shares executed at ₹2,847.50',
                  'time': '2 min ago',
                  'read': false,
                  'details': {
                    'id': 'ORD-2024-001842',
                    'tradeId': 'TRD-2024-001842',
                    'type': 'buy',
                    'company': 'Atirath Industries Ltd (AIL)',
                    'symbol': 'AIL',
                    'qty': 50,
                    'price': 2847.50,
                    'total': 142375.0,
                    'orderType': 'Market',
                    'date': 'Today, 2:30 PM',
                    'status': 'Completed',
                    'negotiationStatus': 'Settled',
                    'escrowStatus': 'Released',
                    'transferStatus': 'Completed',
                    'settlementStatus': 'Completed (T+2)',
                  },
                },
                {
                  'id': 2,
                  'type': 'negotiation',
                  'title': 'Counter Offer Received',
                  'body': 'Priya Mehta countered your AFC sell offer at ₹1,128.00',
                  'time': '1 hr ago',
                  'read': false,
                },
                {
                  'id': 3,
                  'type': 'escrow',
                  'title': 'Escrow Funded',
                  'body': 'ARE escrow ESC-2024-000312 has been funded successfully',
                  'time': '3 hrs ago',
                  'read': false,
                },
                {
                  'id': 4,
                  'type': 'portfolio',
                  'title': 'Portfolio Alert',
                  'body': 'ATL position down 12.5% from your average buy price',
                  'time': 'Yesterday',
                  'read': true,
                },
                {
                  'id': 5,
                  'type': 'system',
                  'title': 'Login from new device',
                  'body': 'iPhone 15 Pro — Mumbai, Maharashtra',
                  'time': '2 days ago',
                  'read': true,
                },
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path.contains('/api/v1/portfolio/mobile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'totalPortfolioValue': 325000.0,
              'formattedTotalPortfolioValue': '₹3.25 L',
              'investedCapital': 300000.0,
              'formattedInvestedCapital': '₹3.00 L',
              'unrealizedPL': 25000.0,
              'formattedUnrealizedPL': '+₹25,000',
              'unrealizedPLPct': 8.33,
              'realizedPL': 0.0,
              'formattedRealizedPL': '₹0',
              'realizedPLPct': 0.0,
              'todayChange': 0.0,
              'todayChangePct': 0.0,
              'totalGainLossPositive': true,
              'allocations': [],
              'holdings': [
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
              ],
              'orders': [],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('{"success":true,"message":"OK"}', 200);
    }));
  });

  group('NotificationCenterScreen Navigation Actions', () {
    testWidgets('Tapping Order notification navigates to OrderDetailsScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: NotificationCenterScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Order Executed'), findsOneWidget);
      await tester.tap(find.text('Order Executed'));
      await tester.pumpAndSettle();

      // Verify navigated to OrderDetailsScreen
      expect(find.byType(OrderDetailsScreen), findsOneWidget);
      expect(find.text('Order Details'), findsOneWidget);
      expect(find.text('ORD-2024-001842'), findsOneWidget);
    });

    testWidgets('Tapping Negotiation notification navigates to NegotiationScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: NotificationCenterScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Counter Offer Received'), findsOneWidget);
      await tester.tap(find.text('Counter Offer Received'));
      await tester.pumpAndSettle();

      expect(find.byType(NegotiationScreen), findsOneWidget);
    });

    testWidgets('Tapping Escrow notification navigates to EscrowScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: NotificationCenterScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Escrow Funded'), findsOneWidget);
      await tester.tap(find.text('Escrow Funded'));
      await tester.pumpAndSettle();

      expect(find.byType(EscrowScreen), findsOneWidget);
      expect(find.text('Escrow & Settlement'), findsOneWidget);
    });

    testWidgets('Tapping Portfolio notification opens that particular holding only (ATL)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: NotificationCenterScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Portfolio Alert'), findsOneWidget);
      await tester.tap(find.text('Portfolio Alert'));
      await tester.pumpAndSettle();

      // Verify navigated to MyHoldingsScreen with only ATL holding
      expect(find.byType(MyHoldingsScreen), findsOneWidget);
      expect(find.text('ATL'), findsOneWidget);
      expect(find.text('Atirath Technology'), findsOneWidget);
      expect(find.text('Showing ATL only'), findsOneWidget);

      // Verify other holdings are NOT shown
      expect(find.text('AIL'), findsNothing);
      expect(find.text('AFC'), findsNothing);
      expect(find.text('ALG'), findsNothing);
    });

    testWidgets('Tapping System notification navigates to FigmaActiveDevicesScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: NotificationCenterScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Login from new device'), findsOneWidget);
      await tester.tap(find.text('Login from new device'));
      await tester.pumpAndSettle();

      expect(find.byType(FigmaActiveDevicesScreen), findsOneWidget);
      expect(find.text('Active Devices'), findsOneWidget);
    });
  });
}

