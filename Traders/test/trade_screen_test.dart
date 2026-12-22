import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traders/models/stock_model.dart';
import 'package:traders/screens/trade_screen.dart';

void main() {
  testWidgets('TradeScreen renders with dynamic API stock (ATG-H) with no DropdownButton assertion crash', (tester) async {
    final dynamicStock = Stock.fromDto(const {
      'symbol': 'ATG-H',
      'shortCode': 'AHIL',
      'name': 'Atirath Holdings Ltd',
      'price': 245.0,
      'change': 35.0,
      'changePercent': 16.67,
      'isGainer': true,
      'dayHigh': 250.0,
      'dayLow': 208.0,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: TradeScreen(
          preselectedStock: dynamicStock,
          initialIsBuy: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify DropdownButton exists and shows the stock symbol
    expect(find.byType(DropdownButton<String>), findsOneWidget);
    expect(find.text('Trade Terminal'), findsOneWidget);
    expect(find.text('Buy ATG-H'), findsOneWidget);
    expect(find.text('₹245.00'), findsWidgets);
  });

  testWidgets('TradeScreen renders safely when preselectedStock is null', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TradeScreen(
          preselectedStock: null,
          initialIsBuy: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DropdownButton<String>), findsOneWidget);
    expect(find.text('Trade Terminal'), findsOneWidget);
  });

  testWidgets('TradeScreen switches between Buy and Sell modes correctly', (tester) async {
    final stock = Stock.fromDto(const {
      'symbol': 'ATG-T',
      'shortCode': 'ATTL',
      'name': 'Atirath Technologies',
      'price': 150.0,
      'change': 5.0,
      'changePercent': 3.45,
      'isGainer': true,
    });

    await tester.pumpWidget(
      MaterialApp(
        home: TradeScreen(preselectedStock: stock),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Sell
    await tester.ensureVisible(find.text('Sell ATG-T'));
    await tester.tap(find.text('Sell ATG-T'));
    await tester.pumpAndSettle();

    expect(find.text('Review Sell Order →'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('🔒 Locked'), findsOneWidget);
  });
}
