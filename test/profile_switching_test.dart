import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/features/home/home_screen.dart';

void main() {
  testWidgets('choosing a member refreshes the home and history screens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MainScreen()));
    await tester.pumpAndSettle();

    expect(find.text('72'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Мария').last);
    await tester.pumpAndSettle();

    expect(find.text('78'), findsOneWidget);
    expect(find.text('72'), findsNothing);

    await tester.tap(find.text('История').last);
    await tester.pumpAndSettle();

    // Only Maria's readings are on screen; Alexander's 70, 71 and 72 are gone.
    expect(find.text('78 уд/мин'), findsOneWidget);
    expect(find.text('76 уд/мин'), findsOneWidget);
    // Newest first: 78 is the latest reading, so it is above 76.
    expect(
      tester.getTopLeft(find.text('78 уд/мин')).dy,
      lessThan(tester.getTopLeft(find.text('76 уд/мин')).dy),
    );
    for (final bpm in [70, 71, 72]) {
      expect(find.text('$bpm уд/мин'), findsNothing);
    }
  });
}