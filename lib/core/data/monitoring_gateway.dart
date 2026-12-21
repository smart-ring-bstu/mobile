import 'dart:math';

import '../models/heart_rate_measurement.dart';
import '../models/monitoring_profile.dart';
import '../models/pulse_baseline.dart';

abstract interface class FamilyPhoneGateway {
  Future<PhoneReading> fetch(RingBinding binding, DateTime now);
}

class DemoFamilyPhoneGateway implements FamilyPhoneGateway {
  final _random = Random();
  int _sequence = 0;
  @override
  Future<PhoneReading> fetch(RingBinding binding, DateTime now) async =>
      PhoneReading(
        binding: binding,
        eventId: '${now.microsecondsSinceEpoch}-${_sequence++}',
        bpm: 55 + _random.nextInt(41),
        time: now,
      );
}

typedef Payload = Map<String, Object>;

abstract interface class AnalysisGateway {
  Future<Payload> send(Payload request);
}

/// Acknowledges receipt locally. No prompts or diagnostic output.
class DemoAnalysisGateway implements AnalysisGateway {
  const DemoAnalysisGateway();
  @override
  Future<Payload> send(Payload request) async => {
    'status': 'demo',
    'type': request['type']!,
  };
}

enum Delivery { idle, offline, sending, demo, received, failed }

class AnalysisResult {
  const AnalysisResult(this.state, [this.text]);
  final Delivery state;
  final String? text;
  static AnalysisResult parse(Payload response) {
    if (response['status'] == 'demo') {
      return const AnalysisResult(Delivery.demo);
    }
    final message = response['message'];
    if (message is! String ||
        message.trim().isEmpty ||
        response['error'] != null) {
      throw const FormatException('message');
    }
    return AnalysisResult(Delivery.received, message.trim());
  }
}

Payload _point(HeartRateMeasurement row) => {
  'bpm': row.bpm,
  'time': row.measuredAt.toUtc().toIso8601String(),
  'source': row.source.name,
};
Payload _context(
  String memberId,
  MonitoringProfile profile,
  String language,
  PulseBaseline baseline,
) => {
  'memberId': memberId,
  'language': language,
  ...baseline.toJson(),
  'conditions': profile.conditions,
  'conditionDetails': profile.details,
};
Payload alertPayload(
  PulseAlert alert,
  MonitoringProfile profile,
  String language,
) {
  if (!alert.complete) throw StateError('Incomplete series');
  return {
    ..._context(alert.initial.memberId, profile, language, alert.baseline),
    'type': alert.high ? 'high' : 'low',
    'initial': _point(alert.initial),
    'repeats': alert.repeats.map(_point).toList(),
    'deviation': alert.deviation,
  };
}

Payload reportPayload(
  String memberId,
  MonitoringProfile profile,
  String language,
  PulseBaseline baseline,
  List<HeartRateMeasurement> history,
) {
  final rows = history.where((v) => v.memberId == memberId).toList();
  final values = rows.map((r) => r.bpm).toList();
  return {
    ..._context(memberId, profile, language, baseline),
    'type': 'analytics',
    'notificationCount': profile.notifications,
    'history': rows.map(_point).toList(),
    'metrics': {
      'count': rows.length,
      if (values.isNotEmpty) ...{
        'min': values.reduce(min),
        'max': values.reduce(max),
        'average': values.reduce((a, b) => a + b) / values.length,
      },
    },
  };
}
