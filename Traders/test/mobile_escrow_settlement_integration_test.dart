import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traders/models/mobile_escrow_models.dart';
import 'package:traders/screens/escrow_screen.dart';
import 'package:traders/services/api_client.dart';
import 'package:traders/services/mobile_escrow_api_service.dart';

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

  // =========================================================================
  // MODEL PARSING TESTS (Matching Backend Provided Samples)
  // =========================================================================
  group('Module 5: Escrow & Settlement Models Parsing Tests', () {
    test('13. EscrowDashboardData.fromJson parses sample backend response', () {
      final sampleJson = {
        "activeEscrowFormatted": "₹12,45,000",
        "pendingFundingFormatted": "₹4,20,000",
        "inTransferFormatted": "₹2,75,000",
        "settledMtdFormatted": "₹45,80,000",
        "activeEscrows": [
          {
            "escrowId": "ESC-2024-000312",
            "companyName": "Atirath Technologies Ltd",
            "sharesCount": 1500,
            "pricePerShare": "₹830.00",
            "totalAmount": "₹12,45,000",
            "statusBadge": "PENDING_FUNDING",
            "statusLabel": "Pending Funding",
            "counterpartyName": "Venkatesh Rao",
            "settlementDeadline": "24 Nov 2026",
            "currentStepIndex": 2,
            "totalSteps": 7
          }
        ],
        "recentlySettled": [
          {
            "settlementId": "SET-2024-00109",
            "escrowId": "ESC-2024-000298",
            "companyName": "Atirath Energy Solutions",
            "sharesCount": 800,
            "totalAmount": "₹6,80,000",
            "settledAt": "18 Nov 2026",
            "statusBadge": "SETTLED"
          }
        ]
      };

      final data = EscrowDashboardData.fromJson(sampleJson);
      expect(data.activeEscrowFormatted, "₹12,45,000");
      expect(data.pendingFundingFormatted, "₹4,20,000");
      expect(data.inTransferFormatted, "₹2,75,000");
      expect(data.settledMtdFormatted, "₹45,80,000");
      expect(data.activeEscrows.length, 1);
      expect(data.activeEscrows.first.escrowId, "ESC-2024-000312");
      expect(data.activeEscrows.first.companyName, "Atirath Technologies Ltd");
      expect(data.activeEscrows.first.sharesCount, 1500);
      expect(data.activeEscrows.first.currentStepIndex, 2);
      expect(data.activeEscrows.first.totalSteps, 7);

      expect(data.recentlySettled.length, 1);
      expect(data.recentlySettled.first.settlementId, "SET-2024-00109");
      expect(data.recentlySettled.first.companyName, "Atirath Energy Solutions");
    });

    test('14. EscrowDetailsData.fromJson parses sample backend response with permission flags', () {
      final sampleJson = {
        "escrowId": "ESC-2024-000312",
        "companyName": "Atirath Technologies Ltd",
        "sharesCount": 1500,
        "pricePerShare": "₹830.00",
        "totalAmount": "₹12,45,000",
        "feeAmount": "₹3,735",
        "netPayable": "₹12,48,735",
        "buyerName": "Sairam V",
        "sellerName": "Venkatesh Rao",
        "statusBadge": "PENDING_FUNDING",
        "statusLabel": "Pending Funding",
        "timeline": [
          {
            "stepNumber": 1,
            "title": "Trade Matched",
            "subtitle": "Order matched on marketplace",
            "timestamp": "21 Nov 2026, 08:30 AM",
            "state": "COMPLETED"
          },
          {
            "stepNumber": 2,
            "title": "Trade Agreement",
            "subtitle": "Agreement digitally signed by both parties",
            "timestamp": "21 Nov 2026, 08:35 AM",
            "state": "COMPLETED"
          },
          {
            "stepNumber": 3,
            "title": "Fund Escrow",
            "subtitle": "Buyer deposits funds into secured escrow account",
            "timestamp": "Pending Buyer Action",
            "state": "CURRENT"
          }
        ],
        "canMakePayment": true,
        "canViewShareLock": false,
        "canViewSettlement": false
      };

      final details = EscrowDetailsData.fromJson(sampleJson);
      expect(details.escrowId, "ESC-2024-000312");
      expect(details.companyName, "Atirath Technologies Ltd");
      expect(details.netPayable, "₹12,48,735");
      expect(details.canMakePayment, isTrue);
      expect(details.canViewShareLock, isFalse);
      expect(details.canViewSettlement, isFalse);
      expect(details.timeline.length, 3);
      expect(details.timeline[0].isCompleted, isTrue);
      expect(details.timeline[2].isCurrent, isTrue);
    });

    test('15. FundEscrowFormData.fromJson parses sample backend response', () {
      final sampleJson = {
        "escrowId": "ESC-2024-000312",
        "companyName": "Atirath Technologies Ltd",
        "totalAmount": "₹12,45,000",
        "platformFee": "₹3,735",
        "netPayable": "₹12,48,735",
        "defaultUpiId": "user@icici",
        "availablePaymentMethods": ["UPI", "NET_BANKING", "NEFT_RTGS"],
        "registeredBanks": [
          {
            "bankName": "HDFC Bank",
            "maskedAccountNumber": "XXXXXX4512",
            "ifsc": "HDFC0001234",
            "isPrimary": true
          }
        ]
      };

      final form = FundEscrowFormData.fromJson(sampleJson);
      expect(form.escrowId, "ESC-2024-000312");
      expect(form.totalAmount, "₹12,45,000");
      expect(form.platformFee, "₹3,735");
      expect(form.netPayable, "₹12,48,735");
      expect(form.defaultUpiId, "user@icici");
      expect(form.availablePaymentMethods, contains("UPI"));
      expect(form.registeredBanks.length, 1);
      expect(form.registeredBanks.first.isPrimary, isTrue);
    });

    test('16. PaymentConfirmationData.fromJson parses sample backend response', () {
      final sampleJson = {
        "paymentId": "PAY-20261121085001",
        "escrowId": "ESC-2024-000312",
        "amountPaid": "₹12,48,735",
        "paymentMethod": "UPI",
        "transactionRef": "TXN-902834019284",
        "paymentStatus": "SUCCESS",
        "paidAt": "21 Nov 2026, 08:50 AM",
        "nextStep": "SHARE_LOCK"
      };

      final receipt = PaymentConfirmationData.fromJson(sampleJson);
      expect(receipt.paymentId, "PAY-20261121085001");
      expect(receipt.escrowId, "ESC-2024-000312");
      expect(receipt.amountPaid, "₹12,48,735");
      expect(receipt.paymentStatus, "SUCCESS");
      expect(receipt.nextStep, "SHARE_LOCK");
    });

    test('17. ShareLockStatusData.fromJson parses sample backend response', () {
      final sampleJson = {
        "escrowId": "ESC-2024-000312",
        "companyName": "Atirath Technologies Ltd",
        "sellerName": "Venkatesh Rao",
        "sharesCount": 1500,
        "isLocked": true,
        "lockStatus": "LOCKED",
        "lockStatusBadge": "Shares Locked",
        "depository": "CDSL",
        "depositoryRefNumber": "CDSL-PLG-89230192",
        "lockedAt": "21 Nov 2026, 08:52 AM",
        "lockExpiry": "24 Nov 2026, 05:00 PM",
        "canProceedToTransfer": true
      };

      final data = ShareLockStatusData.fromJson(sampleJson);
      expect(data.escrowId, "ESC-2024-000312");
      expect(data.isLocked, isTrue);
      expect(data.depository, "CDSL");
      expect(data.canProceedToTransfer, isTrue);
    });

    test('18. ShareTransferDetailsData.fromJson parses sample backend response', () {
      final sampleJson = {
        "escrowId": "ESC-2024-000312",
        "companyName": "Atirath Technologies Ltd",
        "sharesCount": 1500,
        "fromDemat": "IN302001-10000002",
        "fromSellerName": "Venkatesh Rao",
        "toDemat": "IN302001-10000001",
        "toBuyerName": "Sairam V",
        "transferMode": "DIS_SLIP_OFF_MARKET",
        "transferReference": "DIS-202611210850",
        "depositoryStatus": "COMPLETED",
        "transferredAt": "21 Nov 2026, 08:55 AM"
      };

      final data = ShareTransferDetailsData.fromJson(sampleJson);
      expect(data.escrowId, "ESC-2024-000312");
      expect(data.fromDemat, "IN302001-10000002");
      expect(data.toDemat, "IN302001-10000001");
      expect(data.transferMode, "DIS_SLIP_OFF_MARKET");
    });

    test('19. SettlementDetailsData.fromJson parses sample backend response', () {
      final sampleJson = {
        "settlementId": "SET-2024-000312",
        "escrowId": "ESC-2024-000312",
        "companyName": "Atirath Technologies Ltd",
        "sharesCount": 1500,
        "totalSettlementAmount": "₹12,45,000",
        "sellerDisbursedAmount": "₹12,41,265",
        "dematCreditStatus": "CREDITED",
        "buyerDematId": "IN302001-10000001",
        "sellerBankRef": "NEFT-SBI-90283411",
        "settledAt": "21 Nov 2026, 09:00 AM",
        "statusBadge": "SETTLED_SUCCESSFULLY",
        "certificateDownloadUrl": "/api/v1/escrow/mobile/ESC-2024-000312/certificate"
      };

      final data = SettlementDetailsData.fromJson(sampleJson);
      expect(data.settlementId, "SET-2024-000312");
      expect(data.dematCreditStatus, "CREDITED");
      expect(data.certificateDownloadUrl, "/api/v1/escrow/mobile/ESC-2024-000312/certificate");
    });

    test('20. EscrowStatusData.fromJson parses sample backend response', () {
      final sampleJson = {
        "escrowId": "ESC-2024-000312",
        "companyName": "Atirath Technologies Ltd",
        "sharesCount": 1500,
        "amountFormatted": "₹12,45,000",
        "status": "PENDING_FUNDING",
        "statusBadge": "Pending Funding",
        "lastUpdated": "21 Nov 2026, 08:35 AM",
        "timeline": [
          {
            "stepNumber": 1,
            "title": "Trade Matched",
            "subtitle": "Order matched on marketplace",
            "timestamp": "21 Nov 2026, 08:30 AM",
            "state": "COMPLETED"
          }
        ]
      };

      final data = EscrowStatusData.fromJson(sampleJson);
      expect(data.escrowId, "ESC-2024-000312");
      expect(data.amountFormatted, "₹12,45,000");
      expect(data.timeline.length, 1);
    });

    test('21. EscrowStatusViewData.fromJson parses sample backend response', () {
      final sampleJson = {
        "escrowId": "ESC-2024-000312",
        "companyName": "Atirath Technologies Ltd",
        "sharesCount": 1500,
        "amountFormatted": "₹12,45,000",
        "feeFormatted": "₹3,735",
        "buyerName": "Sairam V",
        "buyerDemat": "IN302001-10000001",
        "sellerName": "Venkatesh Rao",
        "sellerDemat": "IN302001-10000002",
        "escrowAccountRef": "ATIRATH-ESCROW-ICICI-0091",
        "depositoryPledgeRef": "CDSL-PLG-89230192",
        "agreementDate": "21 Nov 2026",
        "settlementTargetDate": "24 Nov 2026",
        "statusBadge": "PENDING_FUNDING"
      };

      final data = EscrowStatusViewData.fromJson(sampleJson);
      expect(data.escrowId, "ESC-2024-000312");
      expect(data.escrowAccountRef, "ATIRATH-ESCROW-ICICI-0091");
      expect(data.depositoryPledgeRef, "CDSL-PLG-89230192");
    });
  });

  // =========================================================================
  // API SERVICE INTEGRATION TESTS
  // =========================================================================
  group('Module 5: Escrow API Service Endpoint Invocations', () {
    test('MobileEscrowApiService calls correct endpoints and parses responses', () async {
      final calledPaths = <String>[];

      ApiClient.instance.setHttpClient(MockClient((request) async {
        calledPaths.add(request.url.path);

        if (request.url.path.contains('/escrow/mobile/dashboard')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "activeEscrowFormatted": "₹12,45,000",
                "pendingFundingFormatted": "₹4,20,000",
                "inTransferFormatted": "₹2,75,000",
                "settledMtdFormatted": "₹45,80,000",
                "activeEscrows": [],
                "recentlySettled": []
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.contains('/details')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "escrowId": "ESC-2024-000312",
                "companyName": "Atirath Technologies Ltd",
                "sharesCount": 1500,
                "pricePerShare": "₹830.00",
                "totalAmount": "₹12,45,000",
                "feeAmount": "₹3,735",
                "netPayable": "₹12,48,735",
                "buyerName": "Sairam V",
                "sellerName": "Venkatesh Rao",
                "statusBadge": "PENDING_FUNDING",
                "statusLabel": "Pending Funding",
                "timeline": [],
                "canMakePayment": true,
                "canViewShareLock": false,
                "canViewSettlement": false
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.contains('/fund-form')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "escrowId": "ESC-2024-000312",
                "companyName": "Atirath Technologies Ltd",
                "totalAmount": "₹12,45,000",
                "platformFee": "₹3,735",
                "netPayable": "₹12,48,735",
                "defaultUpiId": "user@icici",
                "availablePaymentMethods": ["UPI"],
                "registeredBanks": []
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.contains('/proceed-payment')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "paymentId": "PAY-20261121085001",
                "escrowId": "ESC-2024-000312",
                "amountPaid": "₹12,48,735",
                "paymentMethod": "UPI",
                "transactionRef": "TXN-902834019284",
                "paymentStatus": "SUCCESS",
                "paidAt": "21 Nov 2026, 08:50 AM",
                "nextStep": "SHARE_LOCK"
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.contains('/share-lock-status')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "escrowId": "ESC-2024-000312",
                "companyName": "Atirath Technologies Ltd",
                "sellerName": "Venkatesh Rao",
                "sharesCount": 1500,
                "isLocked": true,
                "lockStatus": "LOCKED",
                "lockStatusBadge": "Shares Locked",
                "depository": "CDSL",
                "depositoryRefNumber": "CDSL-PLG-89230192",
                "lockedAt": "21 Nov 2026, 08:52 AM",
                "lockExpiry": "24 Nov 2026, 05:00 PM",
                "canProceedToTransfer": true
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.contains('/share-transfer-details')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "escrowId": "ESC-2024-000312",
                "companyName": "Atirath Technologies Ltd",
                "sharesCount": 1500,
                "fromDemat": "IN302001-10000002",
                "fromSellerName": "Venkatesh Rao",
                "toDemat": "IN302001-10000001",
                "toBuyerName": "Sairam V",
                "transferMode": "DIS_SLIP_OFF_MARKET",
                "transferReference": "DIS-202611210850",
                "depositoryStatus": "COMPLETED",
                "transferredAt": "21 Nov 2026, 08:55 AM"
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.contains('/settlement-screen')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "settlementId": "SET-2024-000312",
                "escrowId": "ESC-2024-000312",
                "companyName": "Atirath Technologies Ltd",
                "sharesCount": 1500,
                "totalSettlementAmount": "₹12,45,000",
                "sellerDisbursedAmount": "₹12,41,265",
                "dematCreditStatus": "CREDITED",
                "buyerDematId": "IN302001-10000001",
                "sellerBankRef": "NEFT-SBI-90283411",
                "settledAt": "21 Nov 2026, 09:00 AM",
                "statusBadge": "SETTLED_SUCCESSFULLY",
                "certificateDownloadUrl": "/api/v1/escrow/mobile/ESC-2024-000312/certificate"
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.url.path.contains('/status-view')) {
          return http.Response(
            jsonEncode({
              "success": true,
              "data": {
                "escrowId": "ESC-2024-000312",
                "companyName": "Atirath Technologies Ltd",
                "sharesCount": 1500,
                "amountFormatted": "₹12,45,000",
                "feeFormatted": "₹3,735",
                "buyerName": "Sairam V",
                "buyerDemat": "IN302001-10000001",
                "sellerName": "Venkatesh Rao",
                "sellerDemat": "IN302001-10000002",
                "escrowAccountRef": "ATIRATH-ESCROW-ICICI-0091",
                "depositoryPledgeRef": "CDSL-PLG-89230192",
                "agreementDate": "21 Nov 2026",
                "settlementTargetDate": "24 Nov 2026",
                "statusBadge": "PENDING_FUNDING"
              }
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        return http.Response('{"success": true, "data": {}}', 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }));

      final service = MobileEscrowApiService.instance;

      final dash = await service.getEscrowDashboard();
      expect(dash.success, isTrue);
      expect(dash.data!.activeEscrowFormatted, "₹12,45,000");

      final det = await service.getEscrowDetails("ESC-2024-000312");
      expect(det.success, isTrue);
      expect(det.data!.canMakePayment, isTrue);

      final form = await service.getFundForm("ESC-2024-000312");
      expect(form.success, isTrue);
      expect(form.data!.defaultUpiId, "user@icici");

      final payment = await service.proceedPayment(
        "ESC-2024-000312",
        const ProceedPaymentRequest(paymentMethod: "UPI", upiId: "user@icici"),
      );
      expect(payment.success, isTrue);
      expect(payment.data!.nextStep, "SHARE_LOCK");

      final lock = await service.getShareLockStatus("ESC-2024-000312");
      expect(lock.success, isTrue);
      expect(lock.data!.isLocked, isTrue);

      final transfer = await service.getShareTransferDetails("ESC-2024-000312");
      expect(transfer.success, isTrue);
      expect(transfer.data!.transferMode, "DIS_SLIP_OFF_MARKET");

      final settlement = await service.getSettlementDetails("ESC-2024-000312");
      expect(settlement.success, isTrue);
      expect(settlement.data!.dematCreditStatus, "CREDITED");

      final view = await service.getEscrowStatusView("ESC-2024-000312");
      expect(view.success, isTrue);
      expect(view.data!.escrowAccountRef, "ATIRATH-ESCROW-ICICI-0091");
    });
  });

  // =========================================================================
  // SCREEN WIDGET RENDERING TESTS
  // =========================================================================
  group('Module 5: Escrow Screen UI Integration Tests', () {
    testWidgets('EscrowScreen renders dynamic KPI grid and active escrows from backend',
        (WidgetTester tester) async {
      ApiClient.instance.setHttpClient(MockClient((request) async {
        return http.Response(
          jsonEncode({
            "success": true,
            "data": {
              "activeEscrowFormatted": "₹12,45,000",
              "pendingFundingFormatted": "₹4,20,000",
              "inTransferFormatted": "₹2,75,000",
              "settledMtdFormatted": "₹45,80,000",
              "activeEscrows": [
                {
                  "escrowId": "ESC-2024-000312",
                  "companyName": "Atirath Technologies Ltd",
                  "sharesCount": 1500,
                  "pricePerShare": "₹830.00",
                  "totalAmount": "₹12,45,000",
                  "statusBadge": "PENDING_FUNDING",
                  "statusLabel": "Pending Funding",
                  "counterpartyName": "Venkatesh Rao",
                  "settlementDeadline": "24 Nov 2026",
                  "currentStepIndex": 2,
                  "totalSteps": 7
                }
              ],
              "recentlySettled": [
                {
                  "settlementId": "SET-2024-00109",
                  "escrowId": "ESC-2024-000298",
                  "companyName": "Atirath Energy Solutions",
                  "sharesCount": 800,
                  "totalAmount": "₹6,80,000",
                  "settledAt": "18 Nov 2026",
                  "statusBadge": "SETTLED"
                }
              ]
            }
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }));

      await tester.pumpWidget(
        const MaterialApp(
          home: EscrowScreen(),
        ),
      );

      // Pump to trigger initState API fetch
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify KPI values from API
      expect(find.text("₹12,45,000"), findsWidgets);
      expect(find.text("₹4,20,000"), findsOneWidget);
      expect(find.text("₹2,75,000"), findsOneWidget);
      expect(find.text("₹45,80,000"), findsOneWidget);

      // Verify Active Escrow item
      expect(find.text("ESC-2024-000312"), findsOneWidget);
      expect(find.text("Atirath Technologies Ltd — 1500 shares"), findsOneWidget);
      expect(find.text("Pending Funding"), findsOneWidget);
      expect(find.text("Step 2 of 7"), findsOneWidget);

      // Verify Recently Settled item
      expect(find.text("Atirath Energy Solutions (800 shares)"), findsOneWidget);
      expect(find.text("₹6,80,000"), findsOneWidget);
    });

    testWidgets('EscrowDetailsScreen shows 4 buyer buttons for buyer and only Escrow Status for seller',
        (WidgetTester tester) async {
      final buyerPayload = {
        "escrowId": "ESC-BUY-001",
        "companyFullName": "Atirath Holdings Ltd",
        "shares": 100,
        "pricePerShareFormatted": "₹120",
        "amountFormatted": "₹12,000",
        "buyer": "Sairam V (You)",
        "seller": "Venkatesh Rao",
        "statusBadge": "Funds Received",
        "canFund": true,
        "canLockShares": true,
        "canTransferShares": true,
        "canViewStatus": true,
        "canViewSettlement": true,
      };
      final sellerPayload = {
        "escrowId": "ESC-SELL-001",
        "companyFullName": "Atirath Holdings Ltd",
        "shares": 100,
        "pricePerShareFormatted": "₹120",
        "amountFormatted": "₹12,000",
        "buyer": "Sairam V",
        "seller": "Venkatesh Rao (You)",
        "statusBadge": "Funds Received",
        "canFund": true,
        "canLockShares": true,
        "canTransferShares": true,
        "canViewStatus": true,
        "canViewSettlement": true,
      };

      ApiClient.instance.setHttpClient(MockClient((request) async {
        if (request.url.path.contains('ESC-SELL-001')) {
          return http.Response(
            jsonEncode({"success": true, "data": sellerPayload}),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response(
          jsonEncode({"success": true, "data": buyerPayload}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }));

      // Case 1: Buyer sees Fund Escrow (Make Payment), Share Lock Status, Transfer Status, View Settlement
      await tester.pumpWidget(
        const MaterialApp(
          home: EscrowDetailsScreen(
            key: ValueKey('buyer'),
            escrowId: "ESC-BUY-001",
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Fund Escrow (Make Payment)'), findsOneWidget);
      expect(find.text('Share Lock Status'), findsOneWidget);
      expect(find.text('Transfer Status'), findsOneWidget);
      expect(find.text('View Settlement'), findsOneWidget);
      expect(find.text('Escrow Status'), findsNothing);

      // Case 2: Seller sees ONLY Escrow Status button
      await tester.pumpWidget(
        const MaterialApp(
          home: EscrowDetailsScreen(
            key: ValueKey('seller'),
            escrowId: "ESC-SELL-001",
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Escrow Status'), findsOneWidget);
      expect(find.text('Fund Escrow (Make Payment)'), findsNothing);
      expect(find.text('Share Lock Status'), findsNothing);
      expect(find.text('Transfer Status'), findsNothing);
      expect(find.text('View Settlement'), findsNothing);
    });
  });
}
