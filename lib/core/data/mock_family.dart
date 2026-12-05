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
              relation: 'Владелец аккаунта',
              ring: _ring('ring-1', 85, now),
            ),
            FamilyMember(
              id: '2',
              name: 'Мария',
              relation: 'Член семьи',
              ring: _ring('ring-2', 64, now),
            ),
            FamilyMember(
              id: '3',
              name: 'Дмитрий',
              relation: 'Член семьи',
              ring: _ring('ring-3', 92, now),
            ),
          ],
        ),
        measurements = List.unmodifiable([
          for (final (memberId, readings) in [
            ('1', [70, 71, 72]),
            ('2', [76, 77, 78]),
            ('3', [66, 67, 68]),
          ])
            for (var index = 0; index < readings.length; index++)
              HeartRateMeasurement(
                memberId: memberId,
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
      lastSyncAt: now,
    );
  }
}
