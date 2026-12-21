import 'json_fields.dart';

enum MeasurementSource { demo, simulator, manual, device, phone, unknown }

class HeartRateMeasurement {
  final MeasurementSource source;
  Map<String, dynamic> toJson() => {
    'memberId': memberId,
    'id': id,
    'bpm': bpm,
    'source': source.name,
    'measuredAt': measuredAt.toIso8601String(),
  };
  factory HeartRateMeasurement.fromJson(Map<String, dynamic> j) {
    if ((j['bpm'] as int) <= 0) throw const FormatException('bpm');
    return HeartRateMeasurement(
      memberId: field(j, 'memberId'),
      id: j['id'] as String?,
      bpm: j['bpm'] as int,
      source:
          MeasurementSource.values.asNameMap()[j['source']] ??
          MeasurementSource.unknown,
      measuredAt: DateTime.parse(field(j, 'measuredAt')),
    );
  }
  final String? _id;
  String get id => _id ?? '$memberId-${measuredAt.microsecondsSinceEpoch}-$bpm';
  final String memberId;
  final int bpm;
  final DateTime measuredAt;

  const HeartRateMeasurement({
    required this.memberId,
    required this.bpm,
    required this.measuredAt,
    this._id,
    this.source = MeasurementSource.unknown,
  });
}

HeartRateMeasurement? latestMeasurementFor(
  Iterable<HeartRateMeasurement> measurements,
  String memberId,
) {
  HeartRateMeasurement? latest;
  for (final measurement in measurements) {
    if (measurement.memberId == memberId &&
        (latest == null ||
            !measurement.measuredAt.isBefore(latest.measuredAt))) {
      latest = measurement;
    }
  }
  return latest;
}
