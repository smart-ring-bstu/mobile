import 'json_fields.dart';

enum RingSensorStatus { unknown, ready, error }

class RingDevice {
  Map<String, dynamic> toJson() => {
    'id': id,
    'batteryLevel': batteryLevel,
    'sensorStatus': sensorStatus.name,
    'sensorReady': sensorStatus == RingSensorStatus.ready,
    'isConnected': isConnected,
    'lastSyncAt': lastSyncAt.toIso8601String(),
  };
  factory RingDevice.fromJson(Map<String, dynamic> j) {
    final battery = j['batteryLevel'] as int;
    if (battery < 0 || battery > 100) {
      throw const FormatException('batteryLevel');
    }
    return RingDevice(
      id: field(j, 'id'),
      batteryLevel: battery,
      sensorStatus: j['sensorStatus'] == null
          ? (j['sensorReady'] as bool
                ? RingSensorStatus.ready
                : RingSensorStatus.error)
          : RingSensorStatus.values.byName(field(j, 'sensorStatus')),
      isConnected: j['isConnected'] as bool,
      lastSyncAt: DateTime.parse(field(j, 'lastSyncAt')),
    );
  }
  final String id;
  final int batteryLevel;
  final RingSensorStatus sensorStatus;
  final bool isConnected;
  final DateTime lastSyncAt;

  const RingDevice({
    required this.id,
    required this.batteryLevel,
    required this.sensorStatus,
    required this.isConnected,
    required this.lastSyncAt,
  });

  RingDevice copyWith({
    String? id,
    int? batteryLevel,
    RingSensorStatus? sensorStatus,
    bool? isConnected,
    DateTime? lastSyncAt,
  }) {
    return RingDevice(
      id: id ?? this.id,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      sensorStatus: sensorStatus ?? this.sensorStatus,
      isConnected: isConnected ?? this.isConnected,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    );
  }
}
