import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/core/api_config.dart';
import 'package:traders/models/mobile_negotiation_models.dart';
import 'package:traders/screens/negotiation_screen.dart';
import 'package:traders/screens/notification_center_screen.dart';
import 'package:traders/services/api_client.dart';
import 'package:traders/services/mobile_negotiation_api_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    ApiClient.instance.resetHttpClient();
    await ApiClient.instance.saveTokens(
      accessToken: 'test_access_token',
      refreshToken: 'test_refresh_token',
    );
  });

  tearDown(() {
    ApiClient.instance.resetHttpClient();
  });

  group('Module 1: Negotiation Models Parsing Tests', () {
    test('NegotiationDashboardData parses sample API response correctly', () {
      final sampleJson = {
        "success": true,
        "data": {
          "kpiCounters": {
            "activeCount": 4,
            "agreedCount": 8,
            "actionRequiredCount": 2,
            "unreadNotificationCount": 3
          },
          "negotiations": [
            {
              "negotiationId": 101,
              "negotiationNo": "NEG2509181401",
              "symbol": "ATG-T",
              "companyName": "Atirath Technologies Ltd",
              "logoUrl": "https://images.unsplash.com/photo-1618042164219-62c820f10723",
              "userRole": "BUYER",
              "counterpartyName": "Venkatesh Rao",
              "counterpartyRole": "SELLER",
              "status": "IN_PROGRESS",
              "statusBadge": "Counter Received",
              "statusColor": "orange",
              "originalPrice": 420.00,
              "currentOfferPrice": 412.50,
              "quantity": 1000,
              "totalValue": 412500.00,
              "lastUpdatedFormatted": "10m ago",
              "isActionRequired": true,
              "isAgreed": false
            }
          ]
        }
      };

      final data = NegotiationDashboardData.fromJson(sampleJson['data'] as Map<String, dynamic>);
      expect(data.kpiCounters.activeCount, equals(4));
      expect(data.kpiCounters.agreedCount, equals(8));
      expect(data.kpiCounters.actionRequiredCount, equals(2));
      expect(data.kpiCounters.unreadNotificationCount, equals(3));

      expect(data.negotiations.length, equals(1));
      final item = data.negotiations.first;
      expect(item.negotiationId, equals(101));
      expect(item.negotiationNo, equals("NEG2509181401"));
      expect(item.symbol, equals("ATG-T"));
      expect(item.companyName, equals("Atirath Technologies Ltd"));
      expect(item.userRole, equals("BUYER"));
      expect(item.counterpartyName, equals("Venkatesh Rao"));
      expect(item.counterpartyRole, equals("SELLER"));
      expect(item.status, equals("IN_PROGRESS"));
      expect(item.statusBadge, equals("Counter Received"));
      expect(item.statusColor, equals("orange"));
      expect(item.originalPrice, equals(420.00));
      expect(item.currentOfferPrice, equals(412.50));
      expect(item.quantity, equals(1000));
      expect(item.totalValue, equals(412500.00));
      expect(item.lastUpdatedFormatted, equals("10m ago"));
      expect(item.isActionRequired, isTrue);
      expect(item.isAgreed, isFalse);
    });

    test('NegotiationDetailData parses sample API response with permission flags', () {
      final sampleJson = {
        "negotiationId": 101,
        "negotiationNo": "NEG2509181401",
        "companyName": "Atirath Technologies Ltd",
        "symbol": "ATG-T",
        "status": "IN_PROGRESS",
        "statusBadge": "Counter Received",
        "statusColor": "orange",
        "originalPrice": 420.00,
        "currentOfferPrice": 412.50,
        "quantity": 1000,
        "totalValue": 412500.00,
        "buyerName": "Sairam V",
        "sellerName": "Venkatesh Rao",
        "userRole": "BUYER",
        "canCounter": true,
        "canAccept": true,
        "canReject": true,
        "canViewAgreement": false,
        "expiresInText": "Expires in 18 hrs"
      };

      final details = NegotiationDetailData.fromJson(sampleJson);
      expect(details.negotiationId, equals(101));
      expect(details.buyerName, equals("Sairam V"));
      expect(details.sellerName, equals("Venkatesh Rao"));
      expect(details.canCounter, isTrue);
      expect(details.canAccept, isTrue);
      expect(details.canReject, isTrue);
      expect(details.canViewAgreement, isFalse);
      expect(details.expiresInText, equals("Expires in 18 hrs"));
    });

    test('TradeAgreementData parses sample API response correctly', () {
      final sampleJson = {
        "agreementId": 501,
        "agreementNo": "AGR-NEG2509181401",
        "negotiationId": 101,
        "companyName": "Atirath Technologies Ltd",
        "buyerName": "Sairam V",
        "sellerName": "Venkatesh Rao",
        "agreedPrice": 412.50,
        "agreedQuantity": 1000,
        "totalTradeValue": 412500.00,
        "settlementDateFormatted": "24 Nov 2026 (T+2)",
        "escrowStatus": "FUNDS_LOCKED",
        "buyerConfirmed": true,
        "sellerConfirmed": false,
        "agreementStatus": "PENDING_SELLER_CONFIRMATION"
      };

      final ag = TradeAgreementData.fromJson(sampleJson);
      expect(ag.agreementId, equals(501));
      expect(ag.agreementNo, equals("AGR-NEG2509181401"));
      expect(ag.negotiationId, equals(101));
      expect(ag.agreedPrice, equals(412.50));
      expect(ag.agreedQuantity, equals(1000));
      expect(ag.totalTradeValue, equals(412500.00));
      expect(ag.settlementDateFormatted, equals("24 Nov 2026 (T+2)"));
      expect(ag.escrowStatus, equals("FUNDS_LOCKED"));
      expect(ag.buyerConfirmed, isTrue);
      expect(ag.sellerConfirmed, isFalse);
      expect(ag.agreementStatus, equals("PENDING_SELLER_CONFIRMATION"));
    });

    test('NegotiationHistoryData parses sample API response with isCurrentUser', () {
      final sampleJson = {
        "negotiationId": 101,
        "negotiationNo": "NEG2509181401",
        "timeline": [
          {
            "roundNo": 2,
            "actorName": "Venkatesh Rao",
            "actorRole": "SELLER",
            "actionType": "COUNTER_OFFER",
            "actionTitle": "Counter Offer Received",
            "offeredPrice": 412.50,
            "quantity": 1000,
            "notes": "Reduced price to ₹412.50/share",
            "timestampFormatted": "Today, 03:45 PM",
            "isCurrentUser": false
          },
          {
            "roundNo": 1,
            "actorName": "Sairam V",
            "actorRole": "BUYER",
            "actionType": "OFFER_INITIATED",
            "actionTitle": "Negotiation Initiated",
            "offeredPrice": 405.00,
            "quantity": 1000,
            "notes": "Initial bid",
            "timestampFormatted": "Yesterday, 11:30 AM",
            "isCurrentUser": true
          }
        ]
      };

      final history = NegotiationHistoryData.fromJson(sampleJson);
      expect(history.negotiationId, equals(101));
      expect(history.timeline.length, equals(2));
      expect(history.timeline[0].roundNo, equals(2));
      expect(history.timeline[0].isCurrentUser, isFalse);
      expect(history.timeline[1].roundNo, equals(1));
      expect(history.timeline[1].isCurrentUser, isTrue);
    });

    test('NegotiationNotificationsData parses sample API response', () {
      final sampleJson = {
        "unreadCount": 1,
        "notifications": [
          {
            "notificationId": 302,
            "negotiationId": 101,
            "negotiationNo": "NEG2509181401",
            "title": "New Counter Offer Received",
            "message": "Venkatesh Rao countered at ₹412.50/share for Atirath Technologies Ltd",
            "timeAgo": "10m ago",
            "isUnread": true
          }
        ]
      };

      final notifs = NegotiationNotificationsData.fromJson(sampleJson);
      expect(notifs.unreadCount, equals(1));
      expect(notifs.notifications.length, equals(1));
      final n = notifs.notifications.first;
      expect(n.notificationId, equals(302));
      expect(n.negotiationId, equals(101));
      expect(n.negotiationNo, equals("NEG2509181401"));
      expect(n.title, equals("New Counter Offer Received"));
      expect(n.isUnread, isTrue);
    });
  });

  group('Module 1 & 2: Negotiation API Service & Screen Integration Tests', () {
    test('MobileNegotiationApiService invokes correct endpoints', () async {
      final calledPaths = <String>[];

      ApiClient.instance.setHttpClient(MockClient((request) async {
        calledPaths.add(request.url.path);

        if (request.url.path.contains('/negotiations/mobile/dashboard')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "kpiCounters": {
                  "activeCount": 4,
                  "agreedCount": 8,
                  "actionRequiredCount": 2,
                  "unreadNotificationCount": 3
                },
                "negotiations": [
                  {
                    "negotiationId": 101,
                    "negotiationNo": "NEG2509181401",
                    "symbol": "ATG-T",
                    "companyName": "Atirath Technologies Ltd",
                    "userRole": "BUYER",
                    "counterpartyName": "Venkatesh Rao",
                    "counterpartyRole": "SELLER",
                    "status": "IN_PROGRESS",
                    "statusBadge": "Counter Received",
                    "statusColor": "orange",
                    "originalPrice": 420.00,
                    "currentOfferPrice": 412.50,
                    "quantity": 1000,
                    "totalValue": 412500.00,
                    "lastUpdatedFormatted": "10m ago",
                    "isActionRequired": true,
                    "isAgreed": false
                  }
                ]
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        } else if (request.url.path.contains('/negotiations/mobile/101/details')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "negotiationId": 101,
                "negotiationNo": "NEG2509181401",
                "companyName": "Atirath Technologies Ltd",
                "symbol": "ATG-T",
                "status": "IN_PROGRESS",
                "statusBadge": "Counter Received",
                "statusColor": "orange",
                "originalPrice": 420.00,
                "currentOfferPrice": 412.50,
                "quantity": 1000,
                "totalValue": 412500.00,
                "buyerName": "Sairam V",
                "sellerName": "Venkatesh Rao",
                "userRole": "BUYER",
                "canCounter": true,
                "canAccept": true,
                "canReject": true,
                "canViewAgreement": false,
                "expiresInText": "Expires in 18 hrs"
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        } else if (request.url.path.contains('/negotiations/mobile/101/counter-offer-form')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "currentOfferPrice": 412.50,
                "minPrice": 390.00,
                "maxPrice": 440.00,
                "priceStep": 0.50
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        } else if (request.url.path.contains('/negotiations/mobile/101/counter-offer')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "message": "Counter offer submitted successfully",
              "data": {
                "negotiationId": 101,
                "negotiationNo": "NEG2509181401",
                "status": "IN_PROGRESS",
                "statusBadge": "Counter Sent",
                "currentRound": 3,
                "myOfferPrice": 410.00,
                "quantity": 1000
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        } else if (request.url.path.contains('/negotiations/mobile/101/history')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "negotiationId": 101,
                "negotiationNo": "NEG2509181401",
                "timeline": [
                  {
                    "roundNo": 1,
                    "actorName": "Sairam V",
                    "actorRole": "BUYER",
                    "actionType": "OFFER_INITIATED",
                    "actionTitle": "Negotiation Initiated",
                    "offeredPrice": 405.00,
                    "quantity": 1000,
                    "notes": "Initial bid",
                    "timestampFormatted": "Yesterday, 11:30 AM",
                    "isCurrentUser": true
                  }
                ]
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        } else if (request.url.path.contains('/negotiations/mobile/101/trade-agreement/confirm')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "message": "Trade agreement signed successfully",
              "data": {}
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        } else if (request.url.path.contains('/negotiations/mobile/101/trade-agreement')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "agreementId": 501,
                "agreementNo": "AGR-NEG2509181401",
                "negotiationId": 101,
                "companyName": "Atirath Technologies Ltd",
                "buyerName": "Sairam V",
                "sellerName": "Venkatesh Rao",
                "agreedPrice": 412.50,
                "agreedQuantity": 1000,
                "totalTradeValue": 412500.00,
                "settlementDateFormatted": "24 Nov 2026 (T+2)",
                "escrowStatus": "FUNDS_LOCKED",
                "buyerConfirmed": true,
                "sellerConfirmed": false,
                "agreementStatus": "PENDING_SELLER_CONFIRMATION"
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        } else if (request.url.path.contains('/negotiations/mobile/notifications/302/read')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "message": "Marked read"
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        } else if (request.url.path.contains('/negotiations/mobile/notifications')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "unreadCount": 1,
                "notifications": [
                  {
                    "notificationId": 302,
                    "negotiationId": 101,
                    "negotiationNo": "NEG2509181401",
                    "title": "New Counter Offer Received",
                    "message": "Venkatesh Rao countered at ₹412.50/share for Atirath Technologies Ltd",
                    "timeAgo": "10m ago",
                    "isUnread": true
                  }
                ]
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        return http.Response(jsonEncode({"success": false}), 404);
      }));

      // Test Dashboard API
      final dashResp = await MobileNegotiationApiService.instance.getDashboard(status: 'ALL');
      expect(dashResp.success, isTrue);
      expect(dashResp.data!.negotiations.first.symbol, equals('ATG-T'));

      // Test Details API
      final detResp = await MobileNegotiationApiService.instance.getDetails(101);
      expect(detResp.success, isTrue);
      expect(detResp.data!.canCounter, isTrue);

      // Test Counter Offer Form API
      final formResp = await MobileNegotiationApiService.instance.getCounterOfferForm(101);
      expect(formResp.success, isTrue);
      expect(formResp.data!.minPrice, equals(390.00));

      // Test Submit Counter Offer API
      final submitResp = await MobileNegotiationApiService.instance.submitCounterOffer(
        negotiationId: 101,
        proposedPrice: 410.00,
        remarks: "Counter offer for 1,000 shares.",
        validityHours: 24,
      );
      expect(submitResp.success, isTrue);
      expect(submitResp.data!.myOfferPrice, equals(410.00));

      // Test History API
      final histResp = await MobileNegotiationApiService.instance.getHistory(101);
      expect(histResp.success, isTrue);
      expect(histResp.data!.timeline.first.isCurrentUser, isTrue);

      // Test Trade Agreement API
      final agrResp = await MobileNegotiationApiService.instance.getTradeAgreement(101);
      expect(agrResp.success, isTrue);
      expect(agrResp.data!.agreementId, equals(501));

      // Test Confirm Agreement API
      final confResp = await MobileNegotiationApiService.instance.confirmTradeAgreement(
        negotiationId: 101,
        agreementId: 501,
        passcode: "123456",
      );
      expect(confResp.success, isTrue);

      // Test Notifications API
      final notifResp = await MobileNegotiationApiService.instance.getNotifications();
      expect(notifResp.success, isTrue);
      expect(notifResp.data!.notifications.first.notificationId, equals(302));

      // Test Mark Notification Read API
      final markResp = await MobileNegotiationApiService.instance.markNotificationAsRead(302);
      expect(markResp.success, isTrue);
    });

    testWidgets('NegotiationScreen renders dynamic API data and KPI counters',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      ApiClient.instance.setHttpClient(MockClient((request) async {
        return http.Response(
          jsonEncode({
            "success": true,
            "data": {
              "kpiCounters": {
                "activeCount": 4,
                "agreedCount": 8,
                "actionRequiredCount": 2,
                "unreadNotificationCount": 3
              },
              "negotiations": [
                {
                  "negotiationId": 101,
                  "negotiationNo": "NEG2509181401",
                  "symbol": "ATG-T",
                  "companyName": "Atirath Technologies Ltd",
                  "userRole": "BUYER",
                  "counterpartyName": "Venkatesh Rao",
                  "counterpartyRole": "SELLER",
                  "status": "IN_PROGRESS",
                  "statusBadge": "Counter Received",
                  "statusColor": "orange",
                  "originalPrice": 420.00,
                  "currentOfferPrice": 412.50,
                  "quantity": 1000,
                  "totalValue": 412500.00,
                  "lastUpdatedFormatted": "10m ago",
                  "isActionRequired": true,
                  "isAgreed": false
                }
              ]
            }
          }),
          200,
        );
      }));

      await tester.pumpWidget(
        const MaterialApp(
          home: NegotiationScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify KPI values rendered
      expect(find.text('4'), findsOneWidget); // activeCount
      expect(find.text('8'), findsOneWidget); // agreedCount
      expect(find.text('2'), findsOneWidget); // actionRequiredCount
      expect(find.text('3'), findsAtLeastNWidgets(1)); // unread notification count

      // Verify negotiation card fields rendered
      expect(find.text('ATG-T'), findsOneWidget);
      expect(find.text('Atirath Technologies Ltd'), findsOneWidget);
      expect(find.text('NEG2509181401'), findsOneWidget);
      expect(find.text('Counter Received'), findsOneWidget);
      expect(find.text('Venkatesh Rao'), findsOneWidget);
      expect(find.text('Action Required on this trade'), findsOneWidget);
    });

    testWidgets('NotificationCenterScreen Negotiations filter loads dynamic notifications',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.url.path.contains('/negotiations/mobile/notifications')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "unreadCount": 1,
                "notifications": [
                  {
                    "notificationId": 302,
                    "negotiationId": 101,
                    "negotiationNo": "NEG2509181401",
                    "title": "New Counter Offer Received",
                    "message": "Venkatesh Rao countered at ₹412.50/share for Atirath Technologies Ltd",
                    "timeAgo": "10m ago",
                    "isUnread": true
                  }
                ]
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(jsonEncode({"success": true, "data": {"notifications": []}}), 200);
      }));

      await tester.pumpWidget(
        const MaterialApp(
          home: NotificationCenterScreen(initialFilter: 'Negotiations'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('New Counter Offer Received'), findsOneWidget);
      expect(find.text('Venkatesh Rao countered at ₹412.50/share for Atirath Technologies Ltd'), findsOneWidget);
      expect(find.text('10m ago'), findsOneWidget);
    });
  });
}
