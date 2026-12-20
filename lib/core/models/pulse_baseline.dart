import 'heart_rate_measurement.dart';

/// Demo statistics only. Quantiles use linear interpolation at (n - 1) * p.
class PulseBaseline {
  const PulseBaseline(this.median, this.low, this.high);
  final double median, low, high;
  static PulseBaseline? calculate(
    Iterable<HeartRateMeasurement> rows,
    DateTime now,
  ) {
    final values = <int>[];
    final days = <int>{};
    DateTime? first, last;
    for (final row in rows) {
      final time = row.measuredAt;
      if (time.isAfter(now) || row.bpm <= 0) continue;
      if (first == null || time.isBefore(first)) first = time;
      if (last == null || time.isAfter(last)) last = time;
      days.add(
        time.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerDay,
      );
      values.add(row.bpm);
    }
    if (first == null ||
        last == null ||
        last.difference(first) < const Duration(days: 7) ||
        days.length < 7) {
      return null;
    }
    values.sort();
    double quantile(double p) {
      final pos = (values.length - 1) * p;
      final i = pos.floor();
      return values[i] + (values[pos.ceil()] - values[i]) * (pos - i);
    }

    return PulseBaseline(quantile(.5), quantile(.05), quantile(.95));
  }

  int direction(int bpm) => bpm > high
      ? 1
      : bpm < low
      ? -1
      : 0;
  Map<String, Object> toJson() => {
    'median': median,
    'range': {'low': low, 'high': high},
  };
}

class PulseAlert {
  PulseAlert(this.initial, this.baseline, {this.simulated = false});
  final HeartRateMeasurement initial;
  final PulseBaseline baseline;
  final bool simulated;
  final List<HeartRateMeasurement> _repeats = [];
  List<HeartRateMeasurement> get repeats => List.unmodifiable(_repeats);
  bool get high => initial.bpm > baseline.high;
  bool get complete => _repeats.length == 5;
  DateTime get nextAt =>
      initial.measuredAt.add(Duration(minutes: _repeats.length + 1));
  double get deviation =>
      high ? initial.bpm - baseline.high : baseline.low - initial.bpm;
  bool add(HeartRateMeasurement row) {
    if (complete ||
        row.memberId != initial.memberId ||
        !row.measuredAt.isAtSameMomentAs(nextAt)) {
      return false;
    }
    _repeats.add(row);
    return true;
  }
}
