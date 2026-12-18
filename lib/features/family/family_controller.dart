import '../../core/models/family_snapshot.dart';
import '../../core/models/measurement_period.dart';
import '../../core/models/pulse_stats.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show StringCharacters;

import '../../core/models/family_account.dart';
import '../../core/models/family_member.dart';
import '../../core/models/heart_rate_measurement.dart';
import '../../core/models/ring_device.dart';

/// Holds the family's state for the whole app: the members, their pulse
/// readings and which profile is selected right now.
///
/// Screens read from it and call its methods. When something changes it calls
/// [notifyListeners], and every screen that listens rebuilds itself.
class FamilyController extends ChangeNotifier {
  FamilyController({
    required FamilyAccount account,
    DateTime Function()? clock,
    required List<HeartRateMeasurement> measurements,
    this.syncDelay = const Duration(seconds: 2),
  }) : clock = clock ?? DateTime.now,
       _account = account,
       _members = account.members.toList(),
       _measurements = measurements.toList(),
       _selectedMemberId = account.ownerId;

  /// How long the simulated ring takes to synchronize.
  final Duration syncDelay;

  final List<FamilyMember> _members;
  final List<HeartRateMeasurement> _measurements;
  final Map<String, DateTime> _lastUpdatedByMember = {};
  final Set<String> _syncingMemberIds = {};
  String _selectedMemberId;
  bool _isDisposed = false;

  List<FamilyMember> get members => List.unmodifiable(_members);

  String get selectedMemberId => _selectedMemberId;

  FamilyMember get selectedMember => memberById(_selectedMemberId);

  /// The member with this id. Use only ids from [members].
  FamilyMember memberById(String memberId) {
    return _members.firstWhere((member) => member.id == memberId);
  }

  /// The member's ring, or null when the member has no ring or the id is
  /// unknown. The actions below use it, so a wrong id never crashes the app.
  RingDevice? _ringOf(String memberId) {
    return _members.where((member) => member.id == memberId).firstOrNull?.ring;
  }

  /// Makes [memberId] the current profile. An unknown id changes nothing.
  void selectMember(String memberId) {
    if (memberId == _selectedMemberId) return;
    if (!_members.any((member) => member.id == memberId)) return;

    _selectedMemberId = memberId;
    notifyListeners();
  }

  /// This member's readings only, newest first.
  List<HeartRateMeasurement> historyFor(String memberId) {
    final history = _measurements
        .where((measurement) => measurement.memberId == memberId)
        .toList();
    history.sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    return List.unmodifiable(history);
  }

  HeartRateMeasurement? latestMeasurementOf(String memberId) {
    return latestMeasurementFor(_measurements, memberId);
  }

  DateTime? lastUpdatedOf(String memberId) {
    final measured = latestMeasurementOf(memberId)?.measuredAt;
    final sync = _ringOf(memberId)?.lastSyncAt;
    return _lastUpdatedByMember[memberId] ?? measured ?? sync;
  }

  final FamilyAccount _account;
  final DateTime Function() clock;
  final _interrupted = <String>{};
  bool get disposed => _isDisposed;
  int get measurementCount => _measurements.length;
  bool isSyncing(String memberId) => _syncingMemberIds.contains(memberId);
  factory FamilyController.fromSnapshot(
    FamilySnapshot snapshot, {
    DateTime Function()? clock,
    Duration syncDelay = const Duration(seconds: 2),
  }) {
    final family = FamilyController(
      account: snapshot.account,
      measurements: snapshot.measurements.values.expand((v) => v).toList(),
      clock: clock,
      syncDelay: syncDelay,
    );
    family.selectMember(snapshot.selectedMemberId ?? snapshot.account.ownerId);
    for (final m in family.members) {
      final sync = m.ring?.lastSyncAt;
      final last = family.latestMeasurementOf(m.id)?.measuredAt;
      if (sync != null && last != null && sync.isAfter(last)) {
        family._lastUpdatedByMember[m.id] = sync;
      }
    }
    return family;
  }
  FamilySnapshot toSnapshot() => FamilySnapshot(
    account: FamilyAccount(
      id: _account.id,
      name: _account.name,
      ownerId: _account.ownerId,
      members: _members,
    ),
    selectedMemberId: selectedMemberId,
    measurements: {
      for (final m in _members)
        m.id: _measurements.where((v) => v.memberId == m.id).toList(),
    },
  );
  bool addMember({required String name, required String relation}) {
    name = name.trim();
    relation = relation.trim();
    if (name.characters.length < 2 ||
        name.characters.length > 40 ||
        relation.isEmpty ||
        _members.length >= 12) {
      return false;
    }
    final now = clock();
    var n = _members.length + 1;
    while (_members.any((v) => v.id == '$n' || v.ring?.id == 'ring-$n')) {
      n++;
    }
    _members.add(
      FamilyMember(
        id: '$n',
        name: name,
        relation: relation,
        ring: RingDevice(
          id: 'ring-$n',
          batteryLevel: 100,
          sensorStatus: RingSensorStatus.ready,
          isConnected: true,
          lastSyncAt: now,
        ),
      ),
    );
    notifyListeners();
    return true;
  }

  bool changeBattery(String id, int delta) {
    final ring = _ringOf(id);
    if (ring == null) return false;
    final level = (ring.batteryLevel + delta).clamp(0, 100);
    if (level == ring.batteryLevel) return true;
    if (level == 0 && isSyncing(id)) _interrupted.add(id);
    _replaceRing(
      id,
      ring.copyWith(
        batteryLevel: level,
        isConnected: level > 0 && ring.isConnected,
      ),
    );
    notifyListeners();
    return true;
  }

  bool setConnection(String id, bool connected) {
    final ring = _ringOf(id);
    if (ring == null || (connected && ring.batteryLevel == 0)) return false;
    if (ring.isConnected == connected) return true;
    if (!connected && isSyncing(id)) _interrupted.add(id);
    _replaceRing(id, ring.copyWith(isConnected: connected));
    notifyListeners();
    return true;
  }

  bool? toggleConnection(String memberId) {
    final ring = _ringOf(memberId);
    if (ring == null) return null;
    setConnection(memberId, !ring.isConnected);
    return _ringOf(memberId)?.isConnected;
  }

  bool recordMeasurement(String memberId, int bpm) =>
      recordAt(memberId, bpm, clock(), source: MeasurementSource.manual);
  bool recordAt(
    String memberId,
    int bpm,
    DateTime now, {
    MeasurementSource source = MeasurementSource.simulator,
  }) {
    final ring = _ringOf(memberId);
    if (ring == null ||
        !ring.isConnected ||
        ring.batteryLevel == 0 ||
        bpm <= 0) {
      return false;
    }
    _measurements.add(
      HeartRateMeasurement(
        memberId: memberId,
        bpm: bpm,
        measuredAt: now,
        source: source,
      ),
    );
    _lastUpdatedByMember[memberId] = now;
    return changeBattery(memberId, -1);
  }

  List<HeartRateMeasurement> _window(
    String id,
    MeasurementPeriod period,
    DateTime to,
  ) {
    final from = to.subtract(Duration(days: period.days));
    return historyFor(id)
        .where((v) => !v.measuredAt.isBefore(from) && !v.measuredAt.isAfter(to))
        .toList();
  }

  List<HeartRateMeasurement> measurementsInPeriod(
    String id,
    MeasurementPeriod period,
  ) => _window(id, period, clock());
  int countInPeriod(String id, MeasurementPeriod period) =>
      measurementsInPeriod(id, period).length;
  PulseStats? statsFor(
    String id, {
    MeasurementPeriod period = MeasurementPeriod.day,
  }) {
    final to = clock(), list = _window(id, period, to);
    if (list.isEmpty) return null;
    var min = list.first.bpm, max = min, sum = 0;
    for (final v in list) {
      if (v.bpm < min) min = v.bpm;
      if (v.bpm > max) max = v.bpm;
      sum += v.bpm;
    }
    return PulseStats(
      count: list.length,
      min: min,
      max: max,
      average: sum / list.length,
      from: to.subtract(Duration(days: period.days)),
      to: to,
    );
  }

  /// Simulates syncing one member's ring. Other members can sync at the same
  /// time. Returns false when it could not start or did not finish.
  Future<bool> synchronize(String memberId) async {
    if (isSyncing(memberId) || _ringOf(memberId)?.isConnected != true) {
      return false;
    }

    _syncingMemberIds.add(memberId);
    notifyListeners();

    await Future<void>.delayed(syncDelay);
    if (_isDisposed) return false;

    _syncingMemberIds.remove(memberId);
    final ring = _ringOf(memberId);
    final success = !_interrupted.remove(memberId);
    if (ring != null && ring.isConnected && success) {
      final now = clock();
      _replaceRing(memberId, ring.copyWith(lastSyncAt: now));
      _lastUpdatedByMember[memberId] = now;
    }
    notifyListeners();
    return success && ring?.isConnected == true;
  }

  void _replaceRing(String memberId, RingDevice ring) {
    final index = _members.indexWhere((member) => member.id == memberId);
    _members[index] = _members[index].copyWith(ring: ring);
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
