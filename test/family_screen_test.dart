import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/core/models/family_account.dart';
import 'package:smart_ring/core/models/family_member.dart';
import 'package:smart_ring/features/family/family_controller.dart';
import 'package:smart_ring/features/family/family_screen.dart';
import 'package:smart_ring/features/home/home_screen.dart';

Future<void> openFamily(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: MainScreen()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Вся семья'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists every member with a short ring status, in account order', (
    WidgetTester tester,
  ) async {
    await openFamily(tester);

    expect(find.text('Семья'), findsOneWidget);
    expect(find.text('Участников: 3'), findsOneWidget);
    expect(find.text('Владелец аккаунта\nПодключено · 85%'), findsOneWidget);
    expect(find.text('Член семьи\nПодключено · 64%'), findsOneWidget);
    expect(find.text('Член семьи\nПодключено · 92%'), findsOneWidget);

    // Same order as the account, never sorted by health values.
    final y = [
      'Александр',
      'Мария',
      'Дмитрий',
    ].map((name) => tester.getTopLeft(find.text(name)).dy).toList();
    expect(y[0], lessThan(y[1]));
    expect(y[1], lessThan(y[2]));

    // Only the current profile is marked.
    expect(find.text('Текущий'), findsOneWidget);
    expect(find.text('Выбрать'), findsNWidgets(2));
  });

  testWidgets('choosing a member switches the profile and goes back home', (
    WidgetTester tester,
  ) async {
    await openFamily(tester);

    // Tap the "Выбрать" button inside Maria's card.
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(Card, 'Мария'),
        matching: find.text('Выбрать'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Семья'), findsNothing);
    expect(find.text('Мария'), findsWidgets);
    expect(find.text('Александр'), findsNothing);
    expect(find.text('78'), findsOneWidget);
  });

  testWidgets('a member card opens that member\'s own statistics', (
    WidgetTester tester,
  ) async {
    await openFamily(tester);

    await tester.tap(find.text('Дмитрий'));
    await tester.pumpAndSettle();

    // Dmitry's readings are 66, 67 and 68.
    expect(find.text('Статистика пульса'), findsOneWidget);
    expect(find.text('68'), findsOneWidget);
    expect(find.text('66 уд/мин'), findsOneWidget);
    expect(find.text('67 уд/мин'), findsOneWidget);
    expect(find.text('68 уд/мин'), findsOneWidget);
    expect(find.text('Датчик работает'), findsOneWidget);
    // Nothing from the other members: Alexander's 72, Maria's 76-78.
    for (final bpm in [72, 76, 77, 78]) {
      expect(find.text('$bpm уд/мин'), findsNothing);
    }

    await tester.tap(find.text('Сделать текущим профилем'));
    await tester.pumpAndSettle();

    expect(find.text('Сделать текущим профилем'), findsNothing);
  });

  testWidgets('a member without a ring or readings is shown safely', (
    WidgetTester tester,
  ) async {
    final family = FamilyController(
      account: FamilyAccount(
        id: 'family-2',
        name: 'Семья',
        ownerId: 'a',
        members: const [
          FamilyMember(id: 'a', name: 'Анна', relation: 'Владелец аккаунта'),
        ],
      ),
      measurements: const [],
    );
    addTearDown(family.dispose);

    await tester.pumpWidget(MaterialApp(home: FamilyScreen(family: family)));
    expect(find.text('Владелец аккаунта\nНет кольца'), findsOneWidget);

    await tester.tap(find.text('Анна'));
    await tester.pumpAndSettle();

    expect(find.text('Измерений пока нет'), findsOneWidget);
    expect(find.text('Не привязано'), findsOneWidget);
  });
}