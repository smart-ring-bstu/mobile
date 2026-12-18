import 'package:smart_ring/core/models/family_account.dart';
import 'package:smart_ring/core/models/family_member.dart';
import 'package:smart_ring/features/family/family_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/report_fixture.dart';

import 'package:smart_ring/features/family/family_screen.dart';

void main() {
  testWidgets('family_screen behavior', (t) async {
    final f = fixture();
    addTearDown(f.dispose);
    await t.pumpWidget(localized(FamilyView(family: f)));
    await t.pumpAndSettle();
    Future<void> tap(String label) async {
      final target = find.text(label).last;
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    expect(find.text('Семья'), findsOneWidget);
    expect(
      t.getTopLeft(find.text('Александр')).dy,
      lessThan(t.getTopLeft(find.text('Мария')).dy),
    );
    expect(
      t.getTopLeft(find.text('Мария')).dy,
      lessThan(t.getTopLeft(find.text('Дмитрий')).dy),
    );
    await tap('Мария');
    expect(f.selectedMemberId, '2');
    expect(find.text('Семья'), findsOneWidget);
    await t.tap(find.byIcon(Icons.chevron_right).last);
    await t.pumpAndSettle();
    expect(find.text('Статистика участника'), findsOneWidget);
    expect(f.selectedMemberId, '2');
  });

  testWidgets('S8 member without a ring or readings', (t) async {
    final family = FamilyController(
      account: FamilyAccount(
        id: 'a',
        name: 'Семья',
        ownerId: '1',
        members: const [FamilyMember(id: '1', name: 'Анна', relation: 'owner')],
      ),
      measurements: [],
    );
    addTearDown(family.dispose);
    await t.pumpWidget(localized(FamilyScreen(family: family)));
    await t.pumpAndSettle();
    expect(find.textContaining('Нет кольца'), findsOneWidget);
    await t.tap(find.byIcon(Icons.chevron_right));
    await t.pumpAndSettle();
    expect(find.text('Измерений пока нет'), findsOneWidget);
    expect(find.text('Нет кольца'), findsOneWidget);
  });
}
