import 'support/report_fixture.dart';

import 'package:smart_ring/core/models/measurement_period.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/core/data/mock_family.dart';
import 'package:smart_ring/core/models/family_account.dart';
import 'package:smart_ring/core/models/family_member.dart';
import 'package:smart_ring/features/family/family_controller.dart';

void main() {
  late FamilyController family;
  late int notifications;

  setUp(() {
    // Dated in the past, so a new reading (stamped now) is always the latest.
    final mock = MockFamily(DateTime.utc(2020, 1, 1, 12));
    family = FamilyController(
      account: mock.account,
      measurements: mock.measurements,
      syncDelay: Duration.zero,
    );
    notifications = 0;
    family.addListener(() => notifications++);
  });

  tearDown(() => family.dispose());

  test('starts on the account owner', () {
    expect(family.selectedMemberId, '1');
    expect(family.selectedMember.name, 'Александр');
  });

  test('selecting a member switches the profile and tells the screens', () {
    family.selectMember('2');

    expect(family.selectedMemberId, '2');
    expect(family.latestMeasurementOf(family.selectedMemberId)?.bpm, 64);
    expect(notifications, 1);
  });

  test('selecting the same or an unknown member changes nothing', () {
    family.selectMember('1');
    family.selectMember('no-such-member');

    expect(family.selectedMemberId, '1');
    expect(notifications, 0);
  });

  test('history holds only that member, newest first', () {
    for (final member in family.members) {
      final history = family.historyFor(member.id);

      expect(history, hasLength(119));
      expect(history.every((m) => m.memberId == member.id), isTrue);
      expect(history.first.measuredAt.isAfter(history.last.measuredAt), isTrue);
    }
  });

  test('a new reading for one member leaves the others untouched', () {
    final before = {
      for (final member in family.members)
        member.id: (
          family.latestMeasurementOf(member.id)?.bpm,
          member.ring?.batteryLevel,
          family.historyFor(member.id).length,
        ),
    };

    expect(family.recordMeasurement('2', 99), isTrue);

    expect(family.latestMeasurementOf('2')?.bpm, 99);
    expect(family.memberById('2').ring?.batteryLevel, 63);
    expect(family.historyFor('2'), hasLength(120));
    for (final id in ['1', '3']) {
      expect((
        family.latestMeasurementOf(id)?.bpm,
        family.memberById(id).ring?.batteryLevel,
        family.historyFor(id).length,
      ), before[id]);
    }
  });

  test('turning one ring off does not touch the other rings', () {
    expect(family.toggleConnection('3'), isFalse);

    expect(family.memberById('3').ring?.isConnected, isFalse);
    expect(family.memberById('1').ring?.isConnected, isTrue);
    expect(family.memberById('2').ring?.isConnected, isTrue);
  });

  test('a member without a ring gets no readings and no sync', () async {
    final noRing = FamilyController(
      account: FamilyAccount(
        id: 'family-2',
        name: 'Семья',
        ownerId: 'a',
        members: const [
          FamilyMember(id: 'a', name: 'Анна', relation: 'Владелец аккаунта'),
        ],
      ),
      measurements: const [],
      syncDelay: Duration.zero,
    );
    addTearDown(noRing.dispose);

    expect(noRing.recordMeasurement('a', 70), isFalse);
    expect(noRing.toggleConnection('a'), isNull);
    expect(await noRing.synchronize('a'), isFalse);
    expect(noRing.historyFor('a'), isEmpty);
    expect(noRing.latestMeasurementOf('a'), isNull);
  });

  test('two members can sync at the same time', () async {
    final first = family.synchronize('1');
    final second = family.synchronize('2');

    expect(family.isSyncing('1'), isTrue);
    expect(family.isSyncing('2'), isTrue);
    expect(family.isSyncing('3'), isFalse);
    expect(await family.synchronize('1'), isFalse);

    expect(await first, isTrue);
    expect(await second, isTrue);
    expect(family.isSyncing('1'), isFalse);
    expect(family.isSyncing('2'), isFalse);
  });

  test('actions with an unknown member id change nothing', () async {
    expect(family.recordMeasurement('no-such-member', 70), isFalse);
    expect(family.toggleConnection('no-such-member'), isNull);
    expect(await family.synchronize('no-such-member'), isFalse);
    expect(notifications, 0);
  });

  test('closing the app during a sync stops it safely', () async {
    final mock = MockFamily(DateTime.utc(2020, 1, 1, 12));
    final slow = FamilyController(
      account: mock.account,
      measurements: mock.measurements,
      syncDelay: const Duration(milliseconds: 10),
    );

    final sync = slow.synchronize('1');
    slow.dispose();

    expect(await sync, isFalse);
  });

  test('S2–S3 statistics, isolation, disconnection and limits', () async {
    final f = fixture();
    addTearDown(f.dispose);
    final stamp = f.lastUpdatedOf('3');
    f.toggleConnection('3');
    expect(f.lastUpdatedOf('3'), stamp);
    expect(f.recordMeasurement('3', 90), false);
    expect(await f.synchronize('3'), false);
    expect(f.changeBattery('3', -200), true);
    expect(f.memberById('3').ring!.batteryLevel, 0);
    f.changeBattery('3', 200);
    expect(f.memberById('3').ring!.batteryLevel, 100);
    final stats = f.statsFor('3')!;
    expect([stats.min, stats.average, stats.max, stats.count], [66, 67, 68, 3]);
    expect(
      f.countInPeriod('3', MeasurementPeriod.week),
      greaterThanOrEqualTo(20),
    );
    expect(
      f.countInPeriod('3', MeasurementPeriod.month),
      greaterThanOrEqualTo(100),
    );
    expect(f.addMember(name: ' X ', relation: 'other'), false);
    expect(f.addMember(name: ' Anna ', relation: 'other'), true);
    expect(f.selectedMemberId, '1');
    expect(f.statsFor(f.members.last.id), isNull);
  });
}
