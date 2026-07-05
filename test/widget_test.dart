import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:finance/main.dart';
import 'package:finance/providers/category_provider.dart';
import 'package:finance/providers/transaction_provider.dart';

void main() {
  testWidgets('Dashboard renders successfully smoke test', (WidgetTester tester) async {
    // Build our app under MultiProvider for testing context
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CategoryProvider()),
          ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ],
        child: const MnadhemApp(),
      ),
    );

    // Verify dashboard renders with App Logo/Text
    expect(find.text('mnadhem'), findsOneWidget);
    expect(find.text('Dashboard'), findsAtLeastNWidgets(1));
  });
}
