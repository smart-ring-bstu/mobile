import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class FamilyProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get relation => text()();
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

class Devices extends Table {
  TextColumn get id => text()();
  TextColumn get memberId => text().unique().references(
    FamilyProfiles,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get battery => integer()();
  BoolColumn get connected => boolean()();
  TextColumn get sensor => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class SyncStates extends Table {
  TextColumn get deviceId =>
      text().references(Devices, #id, onDelete: KeyAction.cascade)();
  TextColumn get lastSyncAt => text()();
  @override
  Set<Column> get primaryKey => {deviceId};
}

@TableIndex(name: 'pulse_history', columns: {#memberId, #timeMicros})
class Measurements extends Table {
  TextColumn get memberId =>
      text().references(FamilyProfiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get sequence => integer()();
  TextColumn get readingId => text()();
  IntColumn get bpm => integer()();
  IntColumn get timeMicros => integer()();
  BoolColumn get utc => boolean()();
  TextColumn get source => text().withDefault(const Constant('unknown'))();
  @override
  Set<Column> get primaryKey => {memberId, sequence};
}

class ApplicationSettings extends Table {
  TextColumn get settingKey => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {settingKey};
}

@DriftDatabase(
  tables: [
    FamilyProfiles,
    Devices,
    SyncStates,
    Measurements,
    ApplicationSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'auring'));
  @override
  int get schemaVersion => 2;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(measurements, measurements.source);
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
