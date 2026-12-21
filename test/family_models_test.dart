import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/core/data/mock_family.dart';
import 'package:smart_ring/core/models/family_account.dart';
import 'package:smart_ring/core/models/family_member.dart';
import 'package:smart_ring/core/models/heart_rate_measurement.dart';
import 'package:smart_ring/core/models/ring_device.dart';

void main() {
  final time = DateTime.utc(2026, 12, 4, 12);
  final ring = RingDevice(
    id: 'ring-1',
    batteryLevel: 85,
    sensorStatus: RingSensorStatus.ready,
    isConnected: true,
    lastSyncAt: time,
  );
  final member = FamilyMember(
    id: '1',
    name: 'Alexander',
    relation: 'Owner',
    ring: ring,
  );

  test('ring copy keeps the original and preserves unspecified fields', () {
    final copy = ring.copyWith(batteryLevel: 0, isConnected: false);

    expect(copy.batteryLevel, 0);
    expect(copy.isConnected, isFalse);
    expect(copy.id, ring.id);
    expect(copy.sensorStatus, ring.sensorStatus);
    expect(copy.lastSyncAt, time);
    expect(ring.batteryLevel, 85);
    expect(ring.isConnected, isTrue);
  });

  test('member copy can remove the ring while keeping the profile', () {
    final copy = member.copyWith(ring: null);

    expect(copy.id, member.id);
    expect(copy.name, member.name);
    expect(copy.relation, member.relation);
    expect(copy.ring, isNull);
    expect(member.ring, same(ring));
  });

  test('account keeps its own read-only copy of its members', () {
    final members = [member];
    final account = FamilyAccount(
      id: 'family-1',
      name: 'Family',
      ownerId: member.id,
      members: members,
    );

    members.clear();
    expect(account.id, 'family-1');
    expect(account.name, 'Family');
    expect(account.ownerId, member.id);
    expect(account.members, [member]);
    expect(() => account.members.clear(), throwsUnsupportedError);
  });

  test(
    'latest measurement uses time and ignores newer data for other members',
    () {
      final latest = HeartRateMeasurement(
        memberId: '1',
        bpm: 72,
        measuredAt: time,
      );
      final older = HeartRateMeasurement(
        memberId: '1',
        bpm: 70,
        measuredAt: time.subtract(const Duration(minutes: 2)),
      );
      final anotherMember = HeartRateMeasurement(
        memberId: '2',
        bpm: 80,
        measuredAt: time.add(const Duration(minutes: 1)),
      );
      final measurements = [latest, anotherMember, older];

      expect(latestMeasurementFor(measurements, '1'), same(latest));
      expect(latestMeasurementFor(measurements, '2'), same(anotherMember));
      expect(latestMeasurementFor(measurements, '3'), isNull);
      expect(latestMeasurementFor([], '1'), isNull);
    },
  );

  test(
    'latest measurement keeps the last added record at equal timestamps',
    () {
      final first = HeartRateMeasurement(
        memberId: '1',
        bpm: 70,
        measuredAt: time,
      );
      final second = HeartRateMeasurement(
        memberId: '1',
        bpm: 72,
        measuredAt: time,
      );

      expect(latestMeasurementFor([first, second], '1'), same(second));
    },
  );

  test(
    'mock data preserves the original values and gives each member a ring',
    () {
      final family = MockFamily(time);
      final members = family.account.members;

      expect(members.map((member) => member.ring?.batteryLevel), [85, 64, 92]);
      expect(members.map((member) => member.ring?.id).toSet(), hasLength(3));
      expect(
        members.map(
          (member) => latestMeasurementFor(family.measurements, member.id)?.bpm,
        ),
        [68, 64, 68],
      );
      for (final member in members) {
        expect(
          family.measurements.where(
            (measurement) => measurement.memberId == member.id,
          ),
          hasLength(119),
        );
      }
    },
  );
}
