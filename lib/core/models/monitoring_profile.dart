/// Additional profile data. The ring itself remains in the devices table.
class MonitoringProfile {
  const MonitoringProfile({
    required this.phoneId,
    this.conditions = '',
    this.details = '',
    this.notifications = 0,
  });
  final String phoneId, conditions, details;
  final int notifications;
  MonitoringProfile copyWith({
    String? phoneId,
    String? conditions,
    String? details,
    int? notifications,
  }) => MonitoringProfile(
    phoneId: phoneId ?? this.phoneId,
    conditions: conditions ?? this.conditions,
    details: details ?? this.details,
    notifications: notifications ?? this.notifications,
  );
  Map<String, dynamic> toJson() => {
    'phoneId': phoneId,
    'conditions': conditions,
    'details': details,
    'notifications': notifications,
  };
  factory MonitoringProfile.fromJson(Map<String, dynamic> data) =>
      MonitoringProfile(
        phoneId: data['phoneId'] as String,
        conditions: data['conditions'] as String? ?? '',
        details: data['details'] as String? ?? '',
        notifications: data['notifications'] as int? ?? 0,
      );
  static Map<String, MonitoringProfile> decode(Object? raw) {
    if (raw is! Map<String, dynamic>) return {};
    return raw.map(
      (id, v) =>
          MapEntry(id, MonitoringProfile.fromJson(v as Map<String, dynamic>)),
    );
  }
}

class RingBinding {
  const RingBinding({
    required this.memberId,
    required this.phoneId,
    required this.ringId,
  });
  final String memberId, phoneId, ringId;
  bool matches(RingBinding other) =>
      memberId == other.memberId &&
      phoneId == other.phoneId &&
      ringId == other.ringId;
}

class PhoneReading {
  const PhoneReading({
    required this.binding,
    required this.eventId,
    required this.bpm,
    required this.time,
  });
  final RingBinding binding;
  final String eventId;
  final int bpm;
  final DateTime time;
}

enum BindingResult { bound, invalid, conflict }

enum PulseSignal { bluetoothLost, notWorn, missing, above, below, transmitting }
