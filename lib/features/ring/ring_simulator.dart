import '../../core/models/heart_rate_measurement.dart';
import '../../core/models/pulse_baseline.dart';

import 'dart:async';
import 'dart:math';

import '../family/family_controller.dart';

class RingSimulator {
  RingSimulator({
    required this.family,
    Random? random,
    DateTime Function()? clock,
    this.tick = const Duration(seconds: 5),
    this.enabled = true,
  }) : random = random ?? Random(),
       clock = clock ?? family.clock;
  final FamilyController family;
  final Random random;
  final DateTime Function() clock;
  final Duration tick;
  final bool enabled;
  Timer? _timer;
  bool _disposed = false;
  final _recover = <String, int>{};
  void start() {
    if (_disposed || !enabled || family.disposed) return;
    if (_timer != null) return;
    _timer = Timer.periodic(tick, _step);
    family.addListener(_scheduleRepeats);
    _scheduleRepeats();
  }

  final _series = <String, (PulseAlert, Timer)>{};
  void _scheduleRepeats() {
    if (_timer == null || family.disposed) return;
    for (final member in family.members) {
      final id = member.id;
      final alert = family.alertFor(id);
      final previous = _series[id];
      if (previous != null) {
        if (previous.$1 == alert && !previous.$1.complete) continue;
        previous.$2.cancel();
        _series.remove(id);
      }
      if (alert == null || alert.complete) continue;
      // Device repeats arrive from the device. Phone repeats use the bound gateway.
      if (alert.initial.source == MeasurementSource.device) {
        continue;
      }
      final timer = Timer.periodic(const Duration(minutes: 1), (timer) {
        if (family.disposed || _disposed) {
          stop();
          return;
        }
        if (family.alertFor(id) != alert || alert.complete) {
          timer.cancel();
          return;
        }
        if (alert.initial.source == MeasurementSource.phone) {
          unawaited(family.fetchPhoneRepeat(id, alert));
          return;
        }
        final last = alert.repeats.lastOrNull?.bpm ?? alert.initial.bpm;
        final bpm = max(1, last + random.nextInt(5) - 2);
        family.repeatPulse(id, bpm, alert.nextAt);
      });
      _series[id] = (alert, timer);
    }
  }

  void stop() {
    if (_timer != null) family.removeListener(_scheduleRepeats);
    for (final entry in _series.values) {
      entry.$2.cancel();
    }
    _series.clear();
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    _disposed = true;
    stop();
  }

  void _step(Timer timer) {
    if (family.disposed) {
      stop();
      return;
    }
    for (final member in family.members) {
      if (!timer.isActive || family.disposed) return;
      final ring = member.ring, id = member.id;
      if (ring == null) continue;
      if (!ring.isConnected) {
        if (timer.tick % 3 == 0) family.changeBattery(id, 1);
        if (!timer.isActive || family.disposed) return;
        final left = _recover[id];
        if (left != null) {
          if (left <= 1) {
            _recover.remove(id);
            family.setConnection(id, true);
          } else {
            _recover[id] = left - 1;
          }
        }
        continue;
      }
      _recover.remove(id);
      if (ring.batteryLevel == 0) {
        family.setConnection(id, false);
        continue;
      }
      final alert = family.alertFor(id);
      if (alert != null &&
          !alert.complete &&
          (alert.simulated ||
              alert.initial.source == MeasurementSource.phone ||
              alert.initial.source == MeasurementSource.device)) {
        continue;
      }
      if (timer.tick % 12 == 0 && random.nextInt(3) == 0) {
        _recover[id] = 1 + random.nextInt(3);
        family.setConnection(id, false);
        continue;
      }
      if (!family.canMeasure(id)) continue;
      final last = family.latestMeasurementOf(id)?.bpm ?? 72;
      family.recordAt(
        id,
        (last + random.nextInt(11) - 5).clamp(55, 95),
        clock(),
      );
    }
  }
}
