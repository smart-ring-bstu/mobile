import '../models/family_account.dart';
import '../models/family_member.dart';
import '../models/heart_rate_measurement.dart';
import '../models/ring_device.dart';

class MockFamily {
  final FamilyAccount account;
  final List<HeartRateMeasurement> measurements;

  MockFamily(DateTime now)
    : account = FamilyAccount(
        id: 'family-1',
        name: 'Семья',
        ownerId: '1',
        members: [
          FamilyMember(
            id: '1',
            name: 'Александр',
            relation: 'owner',
            ring: _ring('ring-1', 85, now),
          ),
          FamilyMember(
            id: '2',
            name: 'Мария',
            relation: 'mother',
            ring: _ring('ring-2', 64, now),
          ),
          FamilyMember(
            id: '3',
            name: 'Дмитрий',
            relation: 'son',
            ring: _ring('ring-3', 92, now),
          ),
        ],
      ),
      measurements = List.unmodifiable([
        for (final (id, base) in [('1', 72), ('2', 68), ('3', 66)])
          for (var day = 2; day <= 30; day++)
            for (var slot = 0; slot < 4; slot++)
              HeartRateMeasurement(
                memberId: id,
                source: MeasurementSource.demo,
                bpm: base + [-5, 4, 8, -2][slot] + (day * 7 + slot) % 9 - 4,
                measuredAt: now.subtract(
                  Duration(days: day, hours: 1 + slot * 6),
                ),
              ),
        for (final (memberId, readings) in [
          ('1', [72, 78, 68]),
          ('2', [66, 70, 64]),
          ('3', [66, 67, 68]),
        ])
          for (var index = 0; index < readings.length; index++)
            HeartRateMeasurement(
              memberId: memberId,
              source: MeasurementSource.demo,
              bpm: readings[index],
              measuredAt: now.subtract(
                Duration(minutes: readings.length - index - 1),
              ),
            ),
      ]);

  static RingDevice _ring(String id, int batteryLevel, DateTime now) {
    return RingDevice(
      id: id,
      batteryLevel: batteryLevel,
      sensorStatus: RingSensorStatus.ready,
      isConnected: true,
      lastSyncAt: now.subtract(const Duration(minutes: 2)),
    );
  }
}
