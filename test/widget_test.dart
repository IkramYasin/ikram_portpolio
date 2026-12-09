import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ikram_portpolio/main.dart';
import 'package:ikram_portpolio/services/portfolio_store.dart';

void main() {
  testWidgets('portfolio page renders primary content', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = PortfolioStore();
    await tester.pumpWidget(PortfolioApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('AVAILABLE FOR OPPORTUNITIES'), findsOneWidget);
    expect(find.text('Ikram AI'), findsOneWidget);
  });
}
