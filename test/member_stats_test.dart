import 'package:flutter_test/flutter_test.dart';

import 'support/report_fixture.dart';

import 'package:smart_ring/features/family/member_stats_screen.dart';

void main() {
  testWidgets('member_stats behavior', (t) async {
    final f = fixture();
    addTearDown(f.dispose);
    await t.pumpWidget(localized(MemberStatsScreen(family: f, memberId: '3')));
    await t.pumpAndSettle();
    Future<void> tap(String label) async {
      final target = find.text(label);
      if (target.evaluate().isEmpty) {
        await t.scrollUntilVisible(target, label == '7 дней' ? -160 : 160);
      }
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    expect(find.text('66–68'), findsOneWidget);
    await tap('Сделать текущим');
    expect(f.selectedMemberId, '3');
    await tap('7 дней');
    expect(find.text('66–68'), findsNothing);
    await tap('Измерения');
    expect(find.text('Дмитрий'), findsWidgets);
  });
}
