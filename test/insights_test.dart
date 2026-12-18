import 'package:flutter_test/flutter_test.dart';

import 'support/report_fixture.dart';

import 'package:smart_ring/features/insights/insights_screen.dart';

void main() {
  testWidgets('insights behavior', (t) async {
    final f = fixture();
    addTearDown(f.dispose);
    await t.pumpWidget(localized(InsightsScreen(family: f)));
    await t.pumpAndSettle();
    Future<void> tap(String label) async {
      final target = find.text(label).last;
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    final stats = f.statsFor('1')!;
    expect(find.text('${stats.average.round()} уд/мин'), findsOneWidget);
    expect(find.textContaining('ИИ'), findsNothing);
    await tap('7 дней');
    f.addMember(name: 'Anna', relation: 'other');
    f.selectMember(f.members.last.id);
    await t.pumpAndSettle();
    expect(find.text('Измерений пока нет'), findsOneWidget);
  });
}
