import 'dart:async';

import '../../core/data/monitoring_gateway.dart';
import '../../core/models/pulse_baseline.dart';
import '../../core/models/monitoring_profile.dart';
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
    this.analysis = const DemoAnalysisGateway(),
    FamilyPhoneGateway? phones,
    DateTime Function()? clock,
    required List<HeartRateMeasurement> measurements,
    this.syncDelay = const Duration(seconds: 2),
  }) : phones = phones ?? DemoFamilyPhoneGateway(),
       clock = clock ?? DateTime.now,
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
    AnalysisGateway analysis = const DemoAnalysisGateway(),
    FamilyPhoneGateway? phones,
    DateTime Function()? clock,
    Duration syncDelay = const Duration(seconds: 2),
  }) {
    final family = FamilyController(
      account: snapshot.account,
      analysis: analysis,
      phones: phones,
      measurements: snapshot.measurements.values.expand((v) => v).toList(),
      clock: clock,
      syncDelay: syncDelay,
    );
    family._profiles.addAll(snapshot.monitoring);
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
    monitoring: {for (final m in _members) m.id: profileFor(m.id)},
    measurements: {
      for (final m in _members)
        m.id: _measurements.where((v) => v.memberId == m.id).toList(),
    },
  );
  final AnalysisGateway analysis;
  final FamilyPhoneGateway phones;
  String language = 'en';
  final _alerts = <String, PulseAlert>{};
  final _latched = <String, int>{};
  final _status = <String, AnalysisResult>{};
  final _requests = <String, int>{};
  final _fetching = <String>{};
  bool fetching(String id) => _fetching.contains(id);
  bool get connectedToNetwork => hasInternet(_account.ownerId);
  bool canExchange(String id) => connectedToNetwork && hasInternet(id);
  Future<void> fetchPhoneRepeat(String id, PulseAlert alert) async {
    if (alertFor(id) != alert || alert.complete) return;
    final count = alert.repeats.length;
    await fetchPhoneReading(id, expected: alert);
    if (!_isDisposed &&
        alertFor(id) == alert &&
        alert.repeats.length == count) {
      _interrupt(id);
      notifyListeners();
    }
  }

  Future<bool> fetchPhoneReading(String id, {PulseAlert? expected}) async {
    final binding = bindingFor(id);
    if (binding == null ||
        !canExchange(id) ||
        !canMeasure(id) ||
        !_fetching.add(id)) {
      return false;
    }
    notifyListeners();
    try {
      final event = await phones
          .fetch(binding, expected?.nextAt ?? clock())
          .timeout(const Duration(seconds: 30));
      if (expected != null &&
          (_alerts[id] != expected ||
              !event.time.isAtSameMomentAs(expected.nextAt))) {
        return false;
      }
      return !_isDisposed &&
          canMeasure(id) &&
          binding.matches(event.binding) &&
          receivePhoneReading(event);
    } catch (_) {
      return false;
    } finally {
      _fetching.remove(id);
      if (!_isDisposed) notifyListeners();
    }
  }

  PulseBaseline? baselineFor(String id) => PulseBaseline.calculate(
    _measurements.where((v) => v.memberId == id),
    clock(),
  );
  PulseAlert? alertFor(String id) => _alerts[id];
  PulseSignal signalFor(String id) {
    if (_ringOf(id)?.isConnected != true) return PulseSignal.bluetoothLost;
    if (!isWorn(id)) return PulseSignal.notWorn;
    final row = latestMeasurementOf(id);
    if (!hasSignal(id) || row == null) return PulseSignal.missing;
    final range = _alerts[id]?.complete == false
        ? _alerts[id]!.baseline
        : baselineFor(id);
    return switch (range?.direction(row.bpm)) {
      1 => PulseSignal.above,
      -1 => PulseSignal.below,
      _ => PulseSignal.transmitting,
    };
  }

  int? currentPulse(String id) =>
      canMeasure(id) ? latestMeasurementOf(id)?.bpm : null;
  void _interrupt(String id) {
    if (_alerts[id]?.complete == false) {
      _alerts.remove(id);
      _latched.remove(id);
    }
  }

  void _startAlert(
    HeartRateMeasurement row,
    PulseBaseline range,
    bool simulated,
  ) {
    final id = row.memberId, profile = profileFor(id);
    _alerts[id] = PulseAlert(row, range, simulated: simulated);
    _profiles[id] = profile.copyWith(notifications: profile.notifications + 1);
    _latched[id] = range.direction(row.bpm);
    _requests[id] = (_requests[id] ?? 0) + 1;
    _status.remove(id);
  }

  void _detect(HeartRateMeasurement row, {bool simulated = false}) {
    final id = row.memberId;
    final ongoing = _alerts[id];
    if (ongoing != null && !ongoing.complete && !simulated) {
      if (ongoing.initial.source == MeasurementSource.phone ||
          ongoing.initial.source == MeasurementSource.device) {
        if (row.measuredAt.isAfter(ongoing.nextAt)) {
          _interrupt(id);
        } else {
          return;
        }
      } else {
        return;
      }
    }
    final range = baselineFor(id);
    if (range == null) return;
    final direction = range.direction(row.bpm);
    if (direction == 0) {
      _latched.remove(id);
      return;
    }
    if (simulated || _latched[id] != direction) {
      _startAlert(row, range, simulated);
    }
  }

  bool simulateDeviation(String id, {required bool high}) {
    final range = baselineFor(id);
    if (range == null ||
        !canMeasure(id) ||
        (_ringOf(id)?.batteryLevel ?? 0) < 6) {
      return false;
    }
    final bpm = high
        ? range.high.ceil() + 5
        : (range.low.floor() - 5).clamp(1, range.low.ceil());
    if (range.direction(bpm) == 0) return false;
    return recordAt(id, bpm, clock(), simulated: true);
  }

  bool repeatPulse(String id, int bpm, DateTime time) {
    final alert = _alerts[id];
    if (alert == null ||
        alert.complete ||
        !time.isAtSameMomentAs(alert.nextAt) ||
        !canMeasure(id) ||
        bpm <= 0) {
      return false;
    }
    return recordAt(id, bpm, time, repeat: true);
  }

  AnalysisResult resultFor(String id, {bool report = false}) =>
      _status[report ? 'report:$id' : id] ??
      const AnalysisResult(Delivery.idle);
  Future<void> requestReport(String id) async {
    final range = baselineFor(id);
    if (range == null) return;
    await _send(
      id,
      reportPayload(
        id,
        profileFor(id),
        language,
        range,
        historyFor(id).where((v) => !v.measuredAt.isAfter(clock())).toList(),
      ),
      report: true,
    );
  }

  Future<void> sendAlert(String id) async {
    final alert = _alerts[id];
    if (alert == null || !alert.complete) return;
    await _send(id, alertPayload(alert, profileFor(id), language));
  }

  Future<void> _send(String id, Payload payload, {bool report = false}) async {
    final key = report ? 'report:$id' : id;
    if (_status[key]?.state == Delivery.sending) return;
    final token = (_requests[key] ?? 0) + 1;
    _requests[key] = token;
    if (!canExchange(id)) {
      _status[key] = const AnalysisResult(Delivery.offline);
      notifyListeners();
      return;
    }
    _status[key] = const AnalysisResult(Delivery.sending);
    notifyListeners();
    AnalysisResult result;
    try {
      result = AnalysisResult.parse(
        await analysis.send(payload).timeout(const Duration(seconds: 30)),
      );
    } catch (_) {
      result = const AnalysisResult(Delivery.failed);
    }
    if (!_isDisposed && _requests[key] == token) {
      _status[key] = result;
      notifyListeners();
    }
  }

  final _profiles = <String, MonitoringProfile>{};
  MonitoringProfile profileFor(String id) =>
      _profiles[id] ?? MonitoringProfile(phoneId: 'phone-$id');
  RingBinding? bindingFor(String id) {
    final ring = _ringOf(id);
    return ring == null
        ? null
        : RingBinding(
            memberId: id,
            phoneId: profileFor(id).phoneId,
            ringId: ring.id,
          );
  }

  BindingResult bindRing(
    String id, {
    required String ringId,
    required String phoneId,
  }) {
    ringId = ringId.trim();
    phoneId = phoneId.trim();
    if (!_members.any((m) => m.id == id) ||
        ringId.isEmpty ||
        phoneId.isEmpty ||
        isSyncing(id)) {
      return BindingResult.invalid;
    }
    final existing = _members
        .where((m) => m.ring?.id.toLowerCase() == ringId.toLowerCase())
        .firstOrNull;
    if (existing != null) {
      if (existing.id != id || profileFor(id).phoneId != phoneId) {
        return BindingResult.conflict;
      }
      return BindingResult.bound;
    }
    _profiles[id] = profileFor(id).copyWith(phoneId: phoneId);
    _replaceRing(
      id,
      RingDevice(
        id: ringId,
        batteryLevel: 100,
        sensorStatus: RingSensorStatus.ready,
        isConnected: true,
        lastSyncAt: clock(),
      ),
    );
    _interrupt(id);
    _notWorn.remove(id);
    _missing.remove(id);
    notifyListeners();
    return BindingResult.bound;
  }

  void updateConditions(String id, String conditions, String details) {
    if (!_members.any((m) => m.id == id)) return;
    _profiles[id] = profileFor(id)
        .copyWith(conditions: conditions.trim(), details: details.trim());
    notifyListeners();
  }

  final _notWorn = <String>{},
      _missing = <String>{},
      _offlinePhones = <String>{};
  bool hasInternet(String id) =>
      !_offlinePhones.contains(profileFor(id).phoneId);
  bool isWorn(String id) => !_notWorn.contains(id);
  bool hasSignal(String id) => !_missing.contains(id);
  bool canMeasure(String id) =>
      _ringOf(id)?.isConnected == true && isWorn(id) && hasSignal(id);
  void setInternet(String id, bool online) {
    if (_ringOf(id) == null) return;
    final phone = profileFor(id).phoneId;
    if (online) {
      _offlinePhones.remove(phone);
    } else {
      _offlinePhones.add(phone);
    }
    if (online) {
      for (final member in members) {
        if (canExchange(member.id) &&
            resultFor(member.id).state == Delivery.offline) {
          unawaited(sendAlert(member.id));
        }
      }
    }
    notifyListeners();
  }

  void setWorn(String id, bool worn) {
    if (_ringOf(id) == null) return;
    if (worn) {
      _notWorn.remove(id);
    } else {
      _notWorn.add(id);
      _interrupt(id);
    }
    notifyListeners();
  }

  void setSignal(String id, bool available) {
    if (_ringOf(id) == null) return;
    if (available) {
      _missing.remove(id);
    } else {
      _missing.add(id);
      _interrupt(id);
    }
    notifyListeners();
  }

  bool receivePhoneReading(PhoneReading event) {
    final id = event.binding.memberId;
    final binding = bindingFor(id);
    if (binding == null ||
        !binding.matches(event.binding) ||
        !hasInternet(id) ||
        !hasInternet(_account.ownerId) ||
        event.eventId.trim().isEmpty ||
        event.time.isAfter(clock()) ||
        event.bpm <= 0) {
      return false;
    }
    final key =
        'phone:${Uri.encodeComponent(binding.phoneId)}:${Uri.encodeComponent(binding.ringId)}:${Uri.encodeComponent(event.eventId)}';
    if (_measurements.any((v) => v.memberId == id && v.id == key)) return false;
    final row = HeartRateMeasurement(
      memberId: id,
      bpm: event.bpm,
      measuredAt: event.time,
      id: key,
      source: MeasurementSource.phone,
    );
    final fresh = latestMeasurementOf(id)?.measuredAt;
    final alert = _alerts[id];
    if (alert != null &&
        !alert.complete &&
        alert.initial.source == MeasurementSource.phone &&
        alert.add(row)) {
      if (alert.complete) unawaited(sendAlert(id));
    } else if (fresh == null || !event.time.isBefore(fresh)) {
      _detect(row);
    }
    _measurements.add(row);
    if (fresh == null || !event.time.isBefore(fresh)) {
      _lastUpdatedByMember[id] = event.time;
    }
    notifyListeners();
    return true;
  }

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
    if (level == 0) _interrupt(id);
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
    if (!connected) _interrupt(id);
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
    bool simulated = false,
    bool repeat = false,
  }) {
    final ring = _ringOf(memberId);
    if (ring == null ||
        !canMeasure(memberId) ||
        ring.batteryLevel == 0 ||
        bpm <= 0) {
      return false;
    }
    final row = HeartRateMeasurement(
      memberId: memberId,
      bpm: bpm,
      measuredAt: now,
      source: source,
    );
    if (repeat) {
      if (_alerts[memberId]?.add(row) != true) return false;
    } else if (source == MeasurementSource.device &&
        _alerts[memberId]?.initial.source == source &&
        _alerts[memberId]?.add(row) == true) {
      repeat = true;
    } else {
      _detect(row, simulated: simulated);
    }
    _measurements.add(row);
    _lastUpdatedByMember[memberId] = now;
    changeBattery(memberId, -1);
    if (repeat && _alerts[memberId]?.complete == true && !_isDisposed) {
      unawaited(sendAlert(memberId));
    }
    return true;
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
