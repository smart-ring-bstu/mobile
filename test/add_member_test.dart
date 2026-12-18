import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/report_fixture.dart';

import 'package:smart_ring/features/family/family_screen.dart';

void main() {
  testWidgets('add_member behavior', (t) async {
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

    await tap('Добавить участника');
    await tap('Сохранить');
    expect(find.text('Введите имя от 2 до 40 символов'), findsOneWidget);
    await t.enterText(find.byType(TextField), ' Анна ');
    await tap('Сохранить');
    expect(find.text('Анна'), findsOneWidget);
    expect(f.selectedMemberId, '1');
    expect(f.members.last.ring!.batteryLevel, 100);
    expect(f.members.last.ring!.isConnected, true);
    await t.tap(find.byIcon(Icons.chevron_right).last);
    await t.pumpAndSettle();
    expect(find.text('Измерений пока нет'), findsOneWidget);
  });
}
