import '../models/monitoring_profile.dart';

import 'dart:convert';

import 'package:drift/drift.dart';

import '../models/family_account.dart';
import '../models/family_member.dart';
import '../models/family_snapshot.dart';
import '../models/heart_rate_measurement.dart';
import '../models/ring_device.dart';
import 'app_database.dart';
import 'app_settings_store.dart';
import 'family_repository.dart';
import 'local_store.dart';

class DriftStore implements SnapshotStore {
  DriftStore(this.db);
  final AppDatabase db;
  static const _account = 'account';
  static const _imported = 'preferences_imported';

  @override
  Future<String?> read(String key) async {
    final row = await (db.select(
      db.applicationSettings,
    )..where((t) => t.settingKey.equals(key))).getSingleOrNull();
    return row?.payload;
  }

  @override
  Future<void> write(String key, String value) async {
    await db
        .into(db.applicationSettings)
        .insertOnConflictUpdate(
          ApplicationSetting(settingKey: key, payload: value),
        );
  }

  @override
  Future<void> remove(String key) async {
    await (db.delete(
      db.applicationSettings,
    )..where((t) => t.settingKey.equals(key))).go();
  }

  // Keep the old preferences untouched until a complete transaction commits.
  Future<void> importPreferences(LocalStore legacy) async {
    if (await read(_imported) != null) return;
    final family = await FamilyRepository.readSnapshot(legacy);
    final settings = await AppSettingsStore(legacy).load();
    await db.transaction(() async {
      if (await read(_account) == null && family != null) {
        await _writeFamily(family);
      }
      if (await read(AppSettingsStore.key) == null) {
        await AppSettingsStore(this).save(settings);
      }
      await write(_imported, '1');
    });
  }

  @override
  Future<void> saveFamily(FamilySnapshot snapshot) =>
      db.transaction(() => _writeFamily(snapshot));

  Future<void> _writeFamily(FamilySnapshot snapshot) async {
    final account = snapshot.account;
    await write(
      _account,
      jsonEncode({
        'id': account.id,
        'name': account.name,
        'ownerId': account.ownerId,
        'selected': snapshot.selectedMemberId,
        'monitoring': snapshot.monitoring.map(
          (id, v) => MapEntry(id, v.toJson()),
        ),
      }),
    );
    // The controller only appends readings. Sequence preserves insertion order
    // even when a device reports two equal values at the same timestamp.
    final saved = await db
        .customSelect(
          'SELECT member_id, MAX(sequence) AS last_seq FROM measurements GROUP BY member_id',
        )
        .get();
    final next = {
      for (final row in saved)
        row.read<String>('member_id'): row.read<int>('last_seq') + 1,
    };
    // Release replaced IDs before inserting new ones. SQLite cascades sync rows.
    final bound = {
      for (final member in account.members) member.id: member.ring?.id,
    };
    for (final previous in await db.select(db.devices).get()) {
      if (bound[previous.memberId] != previous.id) {
        await (db.delete(
          db.devices,
        )..where((t) => t.id.equals(previous.id))).go();
      }
    }
    await db.batch((b) {
      for (final (position, m) in account.members.indexed) {
        final profile = FamilyProfile(
          id: m.id,
          name: m.name,
          relation: m.relation,
          position: position,
        );
        b.insert(
          db.familyProfiles,
          profile,
          onConflict: DoUpdate((_) => profile),
        );
        final ring = m.ring;
        if (ring != null) {
          final device = Device(
            id: ring.id,
            memberId: m.id,
            battery: ring.batteryLevel,
            connected: ring.isConnected,
            sensor: ring.sensorStatus.name,
          );
          b.insert(db.devices, device, onConflict: DoUpdate((_) => device));
          final sync = SyncState(
            deviceId: ring.id,
            lastSyncAt: ring.lastSyncAt.toIso8601String(),
          );
          b.insert(db.syncStates, sync, onConflict: DoUpdate((_) => sync));
        }
        final rows =
            snapshot.measurements[m.id] ?? const <HeartRateMeasurement>[];
        for (var i = next[m.id] ?? 0; i < rows.length; i++) {
          final v = rows[i];
          b.insert(
            db.measurements,
            Measurement(
              memberId: m.id,
              sequence: i,
              readingId: v.id,
              bpm: v.bpm,
              timeMicros: v.measuredAt.microsecondsSinceEpoch,
              utc: v.measuredAt.isUtc,
              source: v.source.name,
            ),
          );
        }
      }
    });
  }

  HeartRateMeasurement _reading(Measurement row) => HeartRateMeasurement(
    id: row.readingId,
    memberId: row.memberId,
    bpm: row.bpm,
    measuredAt: DateTime.fromMicrosecondsSinceEpoch(
      row.timeMicros,
      isUtc: row.utc,
    ),
    source:
        MeasurementSource.values.asNameMap()[row.source] ??
        MeasurementSource.unknown,
  );

  Future<List<HeartRateMeasurement>> history(
    String memberId, {
    DateTime? from,
    DateTime? to,
  }) {
    final query = db.select(db.measurements)
      ..where((t) => t.memberId.equals(memberId));
    if (from != null) {
      query.where(
        (t) => t.timeMicros.isBiggerOrEqualValue(from.microsecondsSinceEpoch),
      );
    }
    if (to != null) {
      query.where(
        (t) => t.timeMicros.isSmallerOrEqualValue(to.microsecondsSinceEpoch),
      );
    }
    query.orderBy([
      (t) => OrderingTerm.desc(t.timeMicros),
      (t) => OrderingTerm.desc(t.sequence),
    ]);
    return query.map(_reading).get();
  }

  @override
  Future<FamilySnapshot?> loadFamily() => db.transaction(() async {
    final raw = await read(_account);
    if (raw == null) return null;
    final info = jsonDecode(raw) as Map<String, dynamic>;
    final profiles = await (db.select(
      db.familyProfiles,
    )..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
    final devices = {
      for (final v in await db.select(db.devices).get()) v.memberId: v,
    };
    final sync = {
      for (final v in await db.select(db.syncStates).get())
        v.deviceId: DateTime.parse(v.lastSyncAt),
    };
    RingDevice? ringFor(String id) {
      final v = devices[id];
      if (v == null) return null;
      return RingDevice(
        id: v.id,
        batteryLevel: v.battery,
        isConnected: v.connected,
        sensorStatus: RingSensorStatus.values.byName(v.sensor),
        lastSyncAt: sync[v.id]!,
      );
    }

    final rows =
        await (db.select(db.measurements)..orderBy([
              (t) => OrderingTerm.asc(t.memberId),
              (t) => OrderingTerm.asc(t.sequence),
            ]))
            .get();
    final history = {for (final p in profiles) p.id: <HeartRateMeasurement>[]};
    for (final row in rows) {
      history[row.memberId]!.add(_reading(row));
    }
    return FamilySnapshot(
      account: FamilyAccount(
        id: info['id'] as String,
        name: info['name'] as String,
        ownerId: info['ownerId'] as String,
        members: [
          for (final p in profiles)
            FamilyMember(
              id: p.id,
              name: p.name,
              relation: p.relation,
              ring: ringFor(p.id),
            ),
        ],
      ),
      selectedMemberId: info['selected'] as String?,
      monitoring: MonitoringProfile.decode(info['monitoring']),
      measurements: history,
    );
  });
}
