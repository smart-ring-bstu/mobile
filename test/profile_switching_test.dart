import 'support/report_fixture.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/features/home/home_screen.dart';

void main() {
  testWidgets('choosing a member refreshes the home and history screens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(localized(const MainScreen()));
    await tester.pumpAndSettle();

    expect(find.text('68'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мария').last);
    await tester.pumpAndSettle();

    expect(find.text('64'), findsOneWidget);
    expect(find.text('68'), findsNothing);

    await tester.tap(find.byIcon(Icons.show_chart));
    await tester.pumpAndSettle();

    expect(find.text('Мария'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('64 уд/мин')).dy,
      lessThan(tester.getTopLeft(find.text('70 уд/мин')).dy),
    );
    for (final bpm in [72, 78, 68]) {
      expect(find.text('$bpm уд/мин'), findsNothing);
    }
  });
}
