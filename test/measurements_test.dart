import 'package:flutter_test/flutter_test.dart';

import 'support/report_fixture.dart';

import 'package:smart_ring/features/history/history_screen.dart';

void main() {
  testWidgets('measurements behavior', (t) async {
    final f = fixture();
    addTearDown(f.dispose);
    await t.pumpWidget(localized(HistoryScreen(family: f, memberId: '3')));
    await t.pumpAndSettle();
    Future<void> tap(String label) async {
      final target = find.text(label).last;
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    expect(find.text('Дмитрий'), findsOneWidget);
    expect(find.text('67 уд/мин'), findsWidgets);
    expect(find.text('3'), findsOneWidget);
    await tap('30 дней');
    expect(find.text('115'), findsOneWidget);
    expect(f.selectedMemberId, '1');
    await t.pumpWidget(localized(HistoryScreen(family: f)));
    await t.pumpAndSettle();
    f.addMember(name: 'Anna', relation: 'other');
    f.selectMember(f.members.last.id);
    await t.pumpAndSettle();
    expect(find.text('Измерений пока нет'), findsOneWidget);
  });
}
