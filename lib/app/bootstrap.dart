import '../core/data/monitoring_gateway.dart';
import '../core/data/app_database.dart';
import '../core/data/drift_store.dart';
import 'app_settings_controller.dart';
import '../core/data/app_settings_store.dart';
import '../core/data/family_repository.dart';
import '../core/data/local_store.dart';
import '../core/data/mock_family.dart';
import '../features/family/family_controller.dart';
import '../features/ring/ring_simulator.dart';

class AppBootstrap {
  const AppBootstrap(
    this.settings,
    this.family,
    this.repository,
    this.simulator,
    this.onClosed,
    this.storageError,
  );
  final AppSettingsController settings;
  final FamilyController family;
  final FamilyRepository repository;
  final RingSimulator simulator;
  final Future<void> Function()? onClosed;
  final bool storageError;
}

Future<AppBootstrap> bootstrap({
  bool simulateRing = true,
  LocalStore? store,
  AnalysisGateway analysis = const DemoAnalysisGateway(),
  FamilyPhoneGateway? phones,
}) async {
  AppDatabase? db;
  try {
    if (store == null) {
      db = AppDatabase();
      final drift = DriftStore(db);
      await drift.importPreferences(SharedPreferencesLocalStore());
      store = drift;
    }
    return await _load(store, simulateRing, db?.close, false, analysis, phones);
  } catch (_) {
    try {
      await db?.close();
    } catch (_) {}
    return _load(
      MemoryLocalStore(),
      simulateRing,
      null,
      true,
      analysis,
      phones,
    );
  }
}

Future<AppBootstrap> _load(
  LocalStore store,
  bool simulateRing,
  Future<void> Function()? close,
  bool failed,
  AnalysisGateway analysis,
  FamilyPhoneGateway? phones,
) async {
  final settings = AppSettingsController(AppSettingsStore(store));
  await settings.load();
  final snapshot = await FamilyRepository.readSnapshot(store);
  final FamilyController family;
  if (snapshot == null) {
    final demo = MockFamily(DateTime.now());
    family = FamilyController(
      account: demo.account,
      analysis: analysis,
      phones: phones,
      measurements: demo.measurements,
    );
  } else {
    family = FamilyController.fromSnapshot(
      snapshot,
      analysis: analysis,
      phones: phones,
    );
  }
  final repository = FamilyRepository(store: store, family: family);
  if (snapshot == null) {
    await repository.save();
  }
  repository.attach();
  return AppBootstrap(
    settings,
    family,
    repository,
    RingSimulator(family: family, enabled: simulateRing),
    close,
    failed,
  );
}
