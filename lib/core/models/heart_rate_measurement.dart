class HeartRateMeasurement {
  final String memberId;
  final int bpm;
  final DateTime measuredAt;

  const HeartRateMeasurement({
    required this.memberId,
    required this.bpm,
    required this.measuredAt,
  });
}

HeartRateMeasurement? latestMeasurementFor(
  Iterable<HeartRateMeasurement> measurements,
  String memberId,
) {
  HeartRateMeasurement? latest;
  for (final measurement in measurements) {
    if (measurement.memberId == memberId &&
        (latest == null || !measurement.measuredAt.isBefore(latest.measuredAt))) {
      latest = measurement;
    }
  }
  return latest;
}
