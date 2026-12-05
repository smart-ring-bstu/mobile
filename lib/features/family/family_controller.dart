import 'package:flutter/foundation.dart';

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
    required List<HeartRateMeasurement> measurements,
    this.syncDelay = const Duration(seconds: 2),
  }) : _members = account.members.toList(),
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
    return _lastUpdatedByMember[memberId] ??
        _ringOf(memberId)?.lastSyncAt ??
        latestMeasurementOf(memberId)?.measuredAt;
  }

  bool isSyncing(String memberId) => _syncingMemberIds.contains(memberId);

  /// Turns the member's ring on or off. Returns the new state, or null when
  /// the member has no ring.
  bool? toggleConnection(String memberId) {
    final ring = _ringOf(memberId);
    if (ring == null) return null;

    final isConnected = !ring.isConnected;
    _replaceRing(memberId, ring.copyWith(isConnected: isConnected));
    _lastUpdatedByMember[memberId] = DateTime.now();
    notifyListeners();
    return isConnected;
  }

  /// Saves a pulse reading from the member's ring. The simulated ring spends
  /// 1% of battery on it. Returns false when the member has no ring, because
  /// there is nothing to measure with.
  bool recordMeasurement(String memberId, int bpm) {
    final ring = _ringOf(memberId);
    if (ring == null) return false;

    final now = DateTime.now();
    _measurements.add(
      HeartRateMeasurement(memberId: memberId, bpm: bpm, measuredAt: now),
    );
    _replaceRing(
      memberId,
      ring.copyWith(
        batteryLevel: (ring.batteryLevel - 1).clamp(1, 100).toInt(),
      ),
    );
    _lastUpdatedByMember[memberId] = now;
    notifyListeners();
    return true;
  }

  /// Simulates syncing one member's ring. Other members can sync at the same
  /// time. Returns false when it could not start or did not finish.
  Future<bool> synchronize(String memberId) async {
    if (isSyncing(memberId) || _ringOf(memberId) == null) {
      return false;
    }

    _syncingMemberIds.add(memberId);
    notifyListeners();

    await Future<void>.delayed(syncDelay);
    if (_isDisposed) return false;

    _syncingMemberIds.remove(memberId);
    final ring = _ringOf(memberId);
    if (ring != null) {
      final now = DateTime.now();
      _replaceRing(memberId, ring.copyWith(lastSyncAt: now));
      _lastUpdatedByMember[memberId] = now;
    }
    notifyListeners();
    return ring != null;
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
