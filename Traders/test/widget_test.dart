import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traders/main.dart';
import 'package:traders/screens/splash_screen.dart';

void main() {
  testWidgets('AtirathApp renders SplashScreen on startup', (WidgetTester tester) async {
    await tester.pumpWidget(const AtirathApp());

    // Verify SplashScreen is loaded initially
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
