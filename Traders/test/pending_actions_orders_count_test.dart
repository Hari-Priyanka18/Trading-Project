import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/models/mobile_action_models.dart';
import 'package:traders/screens/home_dashboard_screen.dart';
import 'package:traders/screens/pending_actions_screen.dart';
import 'package:traders/services/api_client.dart';

Map<String, dynamic> _orderJson(int id, {String status = 'OPEN'}) => {
      'orderId': id,
      'orderNo': 'ORD-$id',
      'symbol': 'CSI',
      'companyName': 'CS Interio',
      'side': 'BUY',
      'orderType': 'LIMIT',
      'quantity': 10,
      'price': 500.0,
      'orderValue': 5000.0,
      'status': status,
      'orderDateFormatted': '2026-12-12T10:00:00Z',
    };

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

  test('isOrdersPendingAction and formatOrderCountActionTitle helpers', () {
    expect(
      isOrdersPendingAction(
        targetRoute: 'ORDERS',
        title: '21 Active Orders Pending',
        actionLabel: 'View Orders',
      ),
      isTrue,
    );
    expect(
      isOrdersPendingAction(
        targetRoute: 'ESCROW',
        title: 'Dynamic Escrow Deposit',
        actionLabel: 'Deposit Now →',
      ),
      isFalse,
    );
    expect(
      isOrdersPendingAction(
        targetRoute: 'NOTIFICATIONS',
        title: '24 Unread Notifications',
        actionLabel: 'View Alerts',
      ),
      isFalse,
    );

    expect(formatOrderCountActionTitle('21 Active Orders Pending', 26), '26 Active Orders Pending');
    expect(formatOrderCountActionTitle('Active Orders', 26), '26 Active Orders');
    expect(formatOrderCountActionTitle('21 Active Orders', 0), '0 Active Orders');
  });

  testWidgets('HomeDashboardScreen displays merged MyOrders count (26) in View Orders pending action',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final myOrders = List.generate(21, (i) => _orderJson(i + 1, status: 'OPEN'));
    // 5 additional completed/cancelled orders in /api/v1/trade/orders plus overlap
    final tradeOrders = [
      _orderJson(1, status: 'OPEN'), // duplicate id:1
      ...List.generate(5, (i) => _orderJson(22 + i, status: 'COMPLETED')),
    ];

    ApiClient.instance.setHttpClient(MockClient((request) async {
      final path = request.url.path;
      if (path.contains('/api/v1/dashboard/mobile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'greeting': 'Good afternoon,',
              'userName': 'Harsha',
              'memberId': 'ATG100',
              'pendingActionsCount': 3,
              'pendingActions': [],
              'marketStocks': [],
              'topHoldings': [],
              'recentTransactions': [],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (path.contains('/api/v1/actions/mobile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'totalCount': 3,
              'actions': [
                {
                  'id': 'ACT_KYC_1',
                  'title': 'Complete KYC Verification',
                  'subtitle': 'Submit your identity proof',
                  'urgency': 'HIGH',
                  'urgencyColor': 'RED',
                  'actionLabel': 'Complete KYC',
                  'targetRoute': 'KYC',
                },
                {
                  'id': 'ACT_ORD_1',
                  'title': '21 Active Orders Pending',
                  'subtitle': 'Review your open market orders',
                  'urgency': 'NORMAL',
                  'urgencyColor': 'BLUE',
                  'actionLabel': 'View Orders',
                  'targetRoute': 'ORDERS',
                },
                {
                  'id': 'ACT_NOTIF_1',
                  'title': '24 Unread Notifications',
                  'subtitle': 'Important market or transaction alerts',
                  'urgency': 'LOW',
                  'urgencyColor': 'BLUE',
                  'actionLabel': 'View Alerts',
                  'targetRoute': 'NOTIFICATIONS',
                },
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (path.contains('/api/v1/trade/mobile/my-orders')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'tabCounts': {'ALL': 21},
              'orders': myOrders,
              'totalOrders': 21,
              'currentPage': 1,
              'totalPages': 1,
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (path.contains('/api/v1/trade/orders')) {
        return http.Response(
          jsonEncode({'success': true, 'message': 'OK', 'data': tradeOrders}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (path.contains('/api/v1/portfolio/mobile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {'holdings': [], 'orders': []},
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('{"success":false,"message":"Not Found"}', 404);
    }));

    await tester.pumpWidget(
      const MaterialApp(home: HomeDashboardScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('26 Active Orders Pending'), findsOneWidget);
    expect(find.text('21 Active Orders Pending'), findsNothing);
    expect(find.text('24 Unread Notifications'), findsOneWidget);
    expect(find.text('Complete KYC Verification'), findsOneWidget);
  });

  testWidgets('PendingActionsScreen displays merged MyOrders count (26) in View Orders pending action',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final myOrders = List.generate(26, (i) => _orderJson(i + 1));

    ApiClient.instance.setHttpClient(MockClient((request) async {
      final path = request.url.path;
      if (path.contains('/api/v1/actions/mobile')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'totalCount': 1,
              'actions': [
                {
                  'id': 'ACT_ORD_1',
                  'title': '21 Active Orders Pending',
                  'subtitle': 'Review your open market orders',
                  'urgency': 'NORMAL',
                  'urgencyColor': 'BLUE',
                  'actionLabel': 'View Orders',
                  'targetRoute': 'ORDERS',
                },
              ],
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (path.contains('/api/v1/trade/mobile/my-orders')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'OK',
            'data': {
              'tabCounts': {'ALL': 26},
              'orders': myOrders,
              'totalOrders': 26,
              'currentPage': 1,
              'totalPages': 1,
            },
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (path.contains('/api/v1/trade/orders')) {
        return http.Response(
          jsonEncode({'success': true, 'message': 'OK', 'data': []}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (path.contains('/api/v1/portfolio/mobile')) {
        return http.Response(
          jsonEncode({'success': true, 'message': 'OK', 'data': {'holdings': [], 'orders': []}}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('{"success":false,"message":"Not Found"}', 404);
    }));

    await tester.pumpWidget(
      const MaterialApp(home: PendingActionsScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('26 Active Orders Pending'), findsOneWidget);
    expect(find.text('21 Active Orders Pending'), findsNothing);
  });
}
