import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/core/api_config.dart';
import 'package:traders/core/auth_service.dart';
import 'package:traders/screens/home_dashboard_screen.dart';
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

  group('Mobile HomeDashboard Dynamic API Integration Tests', () {
    test('ApiConfig has dedicated mobile dashboard endpoint configured', () {
      expect(ApiConfig.mobileDashboard, equals('/api/v1/dashboard/mobile'));
    });

    testWidgets('HomeDashboard loads dynamic data from GET /api/v1/dashboard/mobile',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      bool apiCalled = false;

      // Mock backend returning real custom dynamic dashboard payload
      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.url.path.contains('/api/v1/dashboard/mobile')) {
          apiCalled = true;
          expect(request.method, equals('GET'));
          expect(request.headers['Authorization'], contains('Bearer test_mock_jwt_token'));

          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Mobile dashboard data retrieved successfully',
              'data': {
                'greeting': 'Good evening,',
                'userName': 'Vikram Aditya',
                'memberId': 'ATG10888',
                'platformSubtitle': 'Atirath Group Internal Share Trading Platform',
                'totalPortfolioValue': 5280000.0,
                'formattedTotalValue': '₹52.80 L',
                'dayChange': 45200.0,
                'formattedDayChange': '+₹45,200',
                'dayChangePercent': 0.86,
                'formattedDayChangePercent': '+0.86%',
                'dayChangePositive': true,
                'investedValue': 4500000.0,
                'formattedInvestedValue': '₹45,00,000',
                'unrealizedPnL': 780000.0,
                'formattedUnrealizedPnL': '+₹7,80,000',
                'unrealizedPnLPositive': true,
                'realizedPnL': 150000.0,
                'formattedRealizedPnL': '+₹1,50,000',
                'realizedPnLPositive': true,
                'pendingActionsCount': 2,
                'pendingActions': [
                  {
                    'id': 'ACT_ESCROW_1',
                    'title': 'Dynamic Escrow Deposit',
                    'subtitle': 'Deposit ₹2.10 L for AHIL purchase order',
                    'urgency': 'HIGH',
                    'urgencyColor': 'RED',
                    'actionText': 'Deposit Now →',
                    'targetRoute': 'ESCROW',
                  },
                  {
                    'id': 'ACT_NEG_1',
                    'title': 'Special Counter Offer',
                    'subtitle': 'Seller proposed ₹1,210 for 80 shares of AFC',
                    'urgency': 'NORMAL',
                    'urgencyColor': 'BLUE',
                    'actionText': 'Review Offer →',
                    'targetRoute': 'NEGOTIATION',
                  }
                ],
                'marketStocks': [
                  {
                    'companyId': 1,
                    'symbol': 'AHIL',
                    'shortCode': 'AHIL',
                    'name': 'Atirath Holdings Ltd',
                    'sector': 'Holding & Strategic Investments',
                    'price': 985.50,
                    'change': 22.0,
                    'changePercent': 2.28,
                    'isGainer': true,
                    'volume': 42000,
                  },
                  {
                    'companyId': 2,
                    'symbol': 'AFC',
                    'shortCode': 'AFC',
                    'name': 'Atirath Finance Corp',
                    'sector': 'Banking & Financial Services',
                    'price': 1240.00,
                    'change': 15.0,
                    'changePercent': 1.22,
                    'isGainer': true,
                    'volume': 28000,
                  },
                  {
                    'companyId': 3,
                    'symbol': 'ARE',
                    'shortCode': 'ARE',
                    'name': 'Atirath Real Estate',
                    'sector': 'Infrastructure & Real Estate',
                    'price': 650.00,
                    'change': -5.0,
                    'changePercent': -0.76,
                    'isGainer': false,
                    'volume': 15000,
                  }
                ],
                'topHoldings': [
                  {
                    'companyId': 1,
                    'symbol': 'AHIL',
                    'companyName': 'Atirath Holdings Ltd',
                    'shares': '900 shares',
                    'totalShares': 900,
                    'value': '₹8.86 L',
                    'currentValue': 886950.0,
                    'pct': '+18.2%',
                    'pnlPercent': 18.2,
                    'isPositive': true,
                  },
                  {
                    'companyId': 2,
                    'symbol': 'AFC',
                    'companyName': 'Atirath Finance Corp',
                    'shares': '1,500 shares',
                    'totalShares': 1500,
                    'value': '₹18.60 L',
                    'currentValue': 1860000.0,
                    'pct': '+12.5%',
                    'pnlPercent': 12.5,
                    'isPositive': true,
                  }
                ],
                'recentTransactions': [
                  {
                    'id': 201,
                    'isBuy': true,
                    'type': 'Buy',
                    'company': 'AHIL',
                    'companyName': 'Atirath Holdings Ltd',
                    'shares': 60,
                    'price': 985.50,
                    'total': '₹59,130',
                    'date': 'Oct 10, 2026',
                    'status': 'Settled',
                  },
                  {
                    'id': 202,
                    'isBuy': false,
                    'type': 'Sell',
                    'company': 'AFC',
                    'companyName': 'Atirath Finance Corp',
                    'shares': 80,
                    'price': 1240.00,
                    'total': '₹99,200',
                    'date': 'Oct 08, 2026',
                    'status': 'Settled',
                  }
                ]
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('{"success": false, "message": "Not Found"}', 404);
      }));

      // Pump HomeDashboardScreen
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeDashboardScreen(),
        ),
      );

      // Await API request and UI rebuild
      await tester.pumpAndSettle();

      expect(apiCalled, isTrue);

      // Verify dynamic greeting and user name
      expect(find.text('Good evening,'), findsOneWidget);
      expect(find.text('Vikram Aditya'), findsOneWidget);

      // Verify dynamic Hero Card metrics
      expect(find.text('₹52.80 L'), findsOneWidget);
      expect(find.text('+₹45,200 (+0.86%) Today'), findsOneWidget);
      expect(find.text('₹45,00,000'), findsOneWidget);
      expect(find.text('+₹7,80,000'), findsOneWidget);
      expect(find.text('+₹1,50,000'), findsOneWidget);

      // Verify dynamic Pending Actions
      expect(find.text('View All (2)'), findsOneWidget);
      expect(find.text('Dynamic Escrow Deposit'), findsOneWidget);
      expect(find.text('Deposit ₹2.10 L for AHIL purchase order'), findsOneWidget);
      expect(find.text('Deposit Now →'), findsOneWidget);
      expect(find.text('Special Counter Offer'), findsOneWidget);

      // Verify dynamic Group Market Snapshot
      expect(find.text('₹985.50'), findsOneWidget);
      expect(find.text('+2.28%'), findsOneWidget);
      expect(find.text('₹1240.00'), findsOneWidget);
      expect(find.text('+1.22%'), findsOneWidget);

      // Verify dynamic Holdings
      expect(find.text('900 shares'), findsOneWidget);
      expect(find.text('₹8.86 L'), findsOneWidget);
      expect(find.text('+18.2%'), findsOneWidget);
      expect(find.text('1,500 shares'), findsOneWidget);
      expect(find.text('₹18.60 L'), findsOneWidget);
      expect(find.text('+12.5%'), findsOneWidget);

      // Verify dynamic Recent Transactions
      expect(find.text('60 shares @ ₹985.50'), findsOneWidget);
      expect(find.text('₹59,130'), findsOneWidget);
      expect(find.text('Oct 10, 2026'), findsOneWidget);
      expect(find.text('80 shares @ ₹1240.00'), findsOneWidget);
      expect(find.text('₹99,200'), findsOneWidget);
      expect(find.text('Oct 08, 2026'), findsOneWidget);
    });

    testWidgets('HomeDashboard renders clean real empty state for new user (like Kumar with ₹0)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Mock backend returning zero state matching Kumar on web
      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.url.path.contains('/api/v1/dashboard/mobile')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'Mobile dashboard data retrieved successfully',
              'data': {
                'greeting': 'Good afternoon,',
                'userName': 'Kumar',
                'memberId': 'ATG22',
                'platformSubtitle': 'Atirath Group Internal Share Trading Platform',
                'totalPortfolioValue': 0.0,
                'formattedTotalValue': '₹ 0',
                'dayChange': 0.0,
                'formattedDayChange': '+₹0',
                'dayChangePercent': 0.0,
                'formattedDayChangePercent': '+0.00%',
                'dayChangePositive': true,
                'investedValue': 0.0,
                'formattedInvestedValue': '₹ 0',
                'unrealizedPnL': 0.0,
                'formattedUnrealizedPnL': '+₹0',
                'unrealizedPnLPositive': true,
                'realizedPnL': 0.0,
                'formattedRealizedPnL': '+₹0',
                'realizedPnLPositive': true,
                'pendingActionsCount': 0,
                'pendingActions': [],
                'marketStocks': [],
                'topHoldings': [],
                'recentTransactions': []
              }
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('{"success": false, "message": "Not Found"}', 404);
      }));

      await tester.pumpWidget(
        const MaterialApp(
          home: HomeDashboardScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify zero state matching Kumar's web dashboard
      expect(find.text('Good afternoon,'), findsOneWidget);
      expect(find.text('Kumar'), findsOneWidget);
      expect(find.text('₹ 0'), findsAtLeastNWidgets(1));

      // Verify pending actions empty state
      expect(find.text('No pending actions required'), findsOneWidget);
      expect(find.text('View All (0)'), findsNothing);

      // Verify holdings empty state matching Web
      expect(find.text('No active shareholdings yet. Buy shares on the Internal Market to track performance.'), findsOneWidget);
      expect(find.text('Browse Market →'), findsOneWidget);

      // Verify recent transactions empty state
      expect(find.text('No recent transactions yet.'), findsOneWidget);
    });
  });
}
