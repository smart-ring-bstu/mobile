enum RingSensorStatus { unknown, ready, error }

class RingDevice {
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
