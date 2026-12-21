import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/report_fixture.dart';

import 'package:smart_ring/features/ring/ring_screen.dart';

void main() {
  testWidgets('ring_screen behavior', (t) async {
    final f = fixture();
    addTearDown(f.dispose);
    await t.pumpWidget(localized(RingScreen(family: f, memberId: '2')));
    await t.pumpAndSettle();
    Future<void> tap(String label) async {
      final target = find.text(label);
      if (target.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          target,
          label == 'Сгенерировать измерение' ? -150 : 150,
        );
      }
      await Scrollable.ensureVisible(t.element(target), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await tap('Отключить');
    expect(
      t
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Синхронизировать'),
          )
          .onPressed,
      isNull,
    );
    expect(
      t
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Сгенерировать измерение'),
          )
          .onPressed,
      isNull,
    );
    await tap('Восстановить связь');
    await tap('Сгенерировать измерение');
    expect(f.historyFor('2'), hasLength(120));
    expect(f.historyFor('1'), hasLength(119));
    await tap('Пополнить заряд +10%');
    expect(f.memberById('2').ring!.batteryLevel, 73);
  });
}
