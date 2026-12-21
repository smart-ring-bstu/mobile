import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../features/family/family_controller.dart';
import '../models/family_snapshot.dart';
import 'local_store.dart';

class FamilyRepository {
  FamilyRepository({required this.store, required this.family});
  static const key = 'auring.family.v1';
  final LocalStore store;
  final FamilyController family;
  Timer? _timer;
  bool _attached = false;
  int _lastCount = 0;
  Future<void> _tail = Future.value();
  static Future<FamilySnapshot?> readSnapshot(LocalStore store) async {
    if (store is SnapshotStore) return store.loadFamily();
    final raw = await store.read(key);
    try {
      return raw == null
          ? null
          : FamilySnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<FamilySnapshot?> load() => readSnapshot(store);
  void attach() {
    if (_attached) return;
    _attached = true;
    _lastCount = family.measurementCount;
    family.addListener(_schedule);
  }

  void _schedule() {
    if (store is SnapshotStore && _lastCount != family.measurementCount) {
      _lastCount = family.measurementCount;
      save();
      return;
    }
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 300), () {
      save();
    });
  }

  Future<void> save() {
    _timer?.cancel();
    _timer = null;
    final snapshot = family.toSnapshot();
    final target = store;
    final pending = _tail.then(
      (_) => target is SnapshotStore
          ? target.saveFamily(snapshot)
          : target.write(key, jsonEncode(snapshot)),
    );
    _tail = pending.catchError((Object error) {
      debugPrint('Family save failed: $error');
    });
    return pending;
  }

  Future<void> dispose() {
    if (_attached) family.removeListener(_schedule);
    _attached = false;
    return _timer == null ? _tail : save();
  }
}
