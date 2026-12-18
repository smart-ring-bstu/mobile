import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/core/data/app_database.dart';
import 'package:smart_ring/core/data/app_settings_store.dart';
import 'package:smart_ring/core/data/drift_store.dart';
import 'package:smart_ring/core/data/family_repository.dart';
import 'package:smart_ring/core/data/local_store.dart';
import 'package:smart_ring/core/models/app_settings.dart';
import 'package:smart_ring/core/models/heart_rate_measurement.dart';
import 'package:smart_ring/features/family/family_controller.dart';

import 'support/report_fixture.dart';

void main() {
  late Directory temp;
  late File file;
  late AppDatabase db;
  setUp(() async {
    temp = await Directory.systemTemp.createTemp('auring_test_');
    file = File('${temp.path}/family.sqlite');
    db = AppDatabase(NativeDatabase(file));
  });
  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });
  Future<DriftStore> reopen() async {
    await db.close();
    db = AppDatabase(NativeDatabase(file));
    return DriftStore(db);
  }

  test('16: schema 1 upgrades in place and retains measurements', () async {
    final family = fixture();
    addTearDown(family.dispose);
    await DriftStore(db).saveFamily(family.toSnapshot());
    await db.customStatement('ALTER TABLE measurements DROP COLUMN source');
    await db.customStatement('PRAGMA user_version = 1');
    final store = await reopen();
    final data = await store.history('3');
    expect(data, hasLength(119));
    expect(data.first.bpm, 68);
    expect(data.first.source, MeasurementSource.unknown);
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle()).read<int>(
        'user_version',
      ),
      2,
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });
  test(
    '16–17: import once, append, reopen and query separate profiles',
    () async {
      final legacy = MemoryLocalStore(),
          family = fixture(),
          store = DriftStore(db);
      addTearDown(family.dispose);
      family.selectMember('2');
      final raw = jsonDecode(jsonEncode(family.toSnapshot()));
      for (final row in raw['measurements']['2']) {
        row.remove('source');
      }
      await legacy.write(FamilyRepository.key, jsonEncode(raw));
      await AppSettingsStore(legacy)
          .save(const AppSettings(dark: true, localeTag: 'en'));
      await store.importPreferences(legacy);
      final restored = FamilyController.fromSnapshot(
        (await store.loadFamily())!,
        clock: () => now,
      );
      addTearDown(restored.dispose);
      expect(restored.selectedMemberId, '2');
      final repo = FamilyRepository(store: store, family: restored)..attach();
      restored.addMember(name: 'Anna', relation: 'other');
      final id = restored.members.last.id;
      restored.selectMember(id);
      final time = now.add(const Duration(microseconds: 123));
      restored.recordAt(id, 72, time);
      restored.recordAt(id, 72, time, source: MeasurementSource.device);
      restored.recordMeasurement(id, 77);
      restored.setConnection(id, false);
      await repo.dispose();
      final next = await reopen();
      await next.importPreferences(legacy);
      final snapshot = (await next.loadFamily())!;
      expect(snapshot.selectedMemberId, id);
      expect(snapshot.account.members.last.ring!.batteryLevel, 97);
      expect(snapshot.account.members.last.ring!.isConnected, false);
      expect((await AppSettingsStore(next).load()).dark, true);
      expect((await next.history('2')).first.source, MeasurementSource.unknown);
      expect((await next.history('1')).first.source, MeasurementSource.demo);
      final history = await next.history(id);
      expect(history.map((v) => v.source), [
        MeasurementSource.device,
        MeasurementSource.simulator,
        MeasurementSource.manual,
      ]);
      expect(history.first.measuredAt, time);
      expect(await next.history(id, from: time, to: time), hasLength(2));
      expect(await next.history('absent'), isEmpty);
      expect(
        await next.history(
          '3',
          from: now.subtract(const Duration(days: 1)),
          to: now,
        ),
        hasLength(3),
      );
      expect(
        await next.history(
          '3',
          from: now.subtract(const Duration(days: 7)),
          to: now,
        ),
        hasLength(23),
      );
      expect(
        await next.history(
          '3',
          from: now.subtract(const Duration(days: 30)),
          to: now,
        ),
        hasLength(115),
      );
    },
  );
}
