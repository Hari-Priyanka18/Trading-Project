import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/core/api_config.dart';
import 'package:traders/screens/my_holdings_screen.dart';
import 'package:traders/screens/notification_center_screen.dart';
import 'package:traders/screens/pending_actions_screen.dart';
import 'package:traders/screens/portfolio_overview_screen.dart';
import 'package:traders/screens/portfolio_screen.dart';
import 'package:traders/screens/recent_transactions_screen.dart';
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

  group('Dedicated Mobile Endpoints Configuration Tests', () {
    test('ApiConfig has dedicated mobile endpoints configured (not web endpoints)', () {
      expect(ApiConfig.mobilePortfolio, equals('/api/v1/portfolio/mobile'));
      expect(ApiConfig.mobileTransactions, equals('/api/v1/transactions/mobile'));
      expect(ApiConfig.mobileActions, equals('/api/v1/actions/mobile'));
      expect(ApiConfig.mobileNotifications, equals('/api/v1/notifications/mobile'));
      expect(ApiConfig.mobileNotificationsMarkAllRead, equals('/api/v1/notifications/mobile/mark-all-read'));
      expect(ApiConfig.mobileNotificationMarkRead(99), equals('/api/v1/notifications/mobile/99/read'));
    });
  });

  group('Module 1: Portfolio & Holdings Dynamic API Tests', () {
    testWidgets('PortfolioScreen displays dynamic zero/empty state for new user',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      bool portfolioCalled = false;

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.url.path.contains('/api/v1/portfolio/mobile')) {
          portfolioCalled = true;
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
                'unrealizedPLPct': 0.0,
                'realizedPL': 0.0,
                'formattedRealizedPL': '₹0',
                'realizedPLPct': 0.0,
                'todayChange': 0.0,
                'todayChangePct': 0.0,
                'totalGainLossPositive': true,
                'allocations': [],
                'holdings': [],
                'orders': [],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('{"success":true,"message":"OK"}', 200);
      }));

      await tester.pumpWidget(
        const MaterialApp(home: PortfolioScreen()),
      );
      await tester.pumpAndSettle();

      expect(portfolioCalled, isTrue);
      expect(find.text('₹ 0'), findsWidgets);
      expect(find.text('No active shareholdings yet.'), findsOneWidget);
      expect(find.text('No company allocations yet.'), findsOneWidget);
    });

    testWidgets('MyHoldingsScreen renders empty state when user has 0 holdings',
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
                'unrealizedPLPct': 0.0,
                'realizedPL': 0.0,
                'formattedRealizedPL': '₹0',
                'realizedPLPct': 0.0,
                'todayChange': 0.0,
                'todayChangePct': 0.0,
                'totalGainLossPositive': true,
                'allocations': [],
                'holdings': [],
                'orders': [],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('{"success":true,"message":"OK"}', 200);
      }));

      await tester.pumpWidget(
        const MaterialApp(home: MyHoldingsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Active Holdings'), findsOneWidget);
      expect(find.text('No active shareholdings yet. Buy shares on the Internal Market to track performance.'), findsOneWidget);
    });
  });

  group('Module 2: Recent Transactions Dynamic API Tests', () {
    testWidgets('RecentTransactionsScreen loads transactions and handles filter tab re-fetch',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      String? lastFilter;

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.url.path.contains('/api/v1/transactions/mobile')) {
          lastFilter = request.url.queryParameters['filter'];
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'OK',
              'data': {
                'totalCount': 1,
                'transactions': [
                  {
                    'id': 'TXN-99123',
                    'type': 'buy',
                    'company': 'AHIL',
                    'companyName': 'Atirath Holdings Ltd',
                    'shares': 50,
                    'price': 940.50,
                    'total': 47025.0,
                    'formattedTotal': '₹47,025',
                    'date': 'Nov 13, 2026',
                    'status': 'settled',
                    'isBuy': true,
                  },
                ],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('{"success":true,"message":"OK"}', 200);
      }));

      await tester.pumpWidget(
        const MaterialApp(home: RecentTransactionsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('TXN-99123 · 50 shares @ ₹940.50'), findsOneWidget);
      expect(find.text('₹47,025'), findsOneWidget);
      expect(find.text('SETTLED'), findsOneWidget);

      // Tap 'Sell' filter chip
      await tester.tap(find.widgetWithText(ChoiceChip, 'Sell'));
      await tester.pumpAndSettle();

      expect(lastFilter, equals('sell'));
    });
  });

  group('Module 3: Pending Actions Dynamic API Tests', () {
    testWidgets('PendingActionsScreen renders dynamic actions from backend',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.url.path.contains('/api/v1/actions/mobile')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'OK',
              'data': {
                'totalCount': 1,
                'bannerText': '1 action requires your attention to ensure smooth trade settlement.',
                'bannerType': 'WARNING',
                'actions': [
                  {
                    'id': 'ACT_KYC_1',
                    'iconType': 'shield',
                    'title': 'Complete KYC Verification',
                    'subtitle': 'Submit your identity proof to unlock full trading privileges.',
                    'urgency': 'HIGH',
                    'urgencyColor': 'RED',
                    'actionLabel': 'Complete KYC',
                    'targetRoute': 'KYC',
                  },
                ],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('{"success":true,"message":"OK"}', 200);
      }));

      await tester.pumpWidget(
        const MaterialApp(home: PendingActionsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 action requires your attention to ensure smooth trade settlement.'), findsOneWidget);
      expect(find.text('Complete KYC Verification'), findsOneWidget);
      expect(find.text('Complete KYC'), findsOneWidget);
      expect(find.text('HIGH'), findsOneWidget);
    });

    testWidgets('PendingActionsScreen renders positive clean state when 0 actions pending',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.url.path.contains('/api/v1/actions/mobile')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'OK',
              'data': {
                'totalCount': 0,
                'bannerText': 'Your account is in good standing. No pending actions require your immediate attention.',
                'bannerType': 'INFO',
                'actions': [],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('{"success":true,"message":"OK"}', 200);
      }));

      await tester.pumpWidget(
        const MaterialApp(home: PendingActionsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your account is in good standing. No pending actions require your immediate attention.'), findsOneWidget);
      expect(find.text('All Caught Up!'), findsOneWidget);
      expect(find.text('There are no pending actions or approvals waiting for you.'), findsOneWidget);
    });
  });

  group('Module 4: Notifications Center Dynamic API Tests', () {
    testWidgets('NotificationCenterScreen fetches, displays, and marks all as read',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      bool markAllCalled = false;

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.url.path.contains('/api/v1/notifications/mobile/mark-all-read')) {
          markAllCalled = true;
          return http.Response('{"success":true,"message":"All marked read"}', 200, headers: {'content-type': 'application/json'});
        }
        if (request.url.path.contains('/api/v1/notifications/mobile')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'OK',
              'data': {
                'totalCount': 1,
                'unreadCount': 1,
                'tradeCount': 1,
                'systemCount': 0,
                'notifications': [
                  {
                    'id': 10,
                    'type': 'trade',
                    'title': 'Order Placed Successfully',
                    'body': 'Your buy order for 100 AHIL shares has been placed.',
                    'time': 'Just now',
                    'read': false,
                  },
                ],
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('{"success":true,"message":"OK"}', 200);
      }));

      await tester.pumpWidget(
        const MaterialApp(home: NotificationCenterScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Order Placed Successfully'), findsOneWidget);
      expect(find.text('Your buy order for 100 AHIL shares has been placed.'), findsOneWidget);

      // Tap 'Mark all read' in AppBar
      expect(find.text('Mark all read'), findsWidgets);
      await tester.tap(find.text('Mark all read').first);
      await tester.pumpAndSettle();

      expect(markAllCalled, isTrue);
    });
  });
}
