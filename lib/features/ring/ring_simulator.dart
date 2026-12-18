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
    _timer ??= Timer.periodic(tick, _step);
  }

  void stop() {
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
      if (timer.tick % 12 == 0 && random.nextInt(3) == 0) {
        _recover[id] = 1 + random.nextInt(3);
        family.setConnection(id, false);
        continue;
      }
      final last = family.latestMeasurementOf(id)?.bpm ?? 72;
      family.recordAt(
        id,
        (last + random.nextInt(11) - 5).clamp(55, 95),
        clock(),
      );
    }
  }
}
