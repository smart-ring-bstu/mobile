import 'dart:convert';

import '../models/app_settings.dart';
import 'local_store.dart';

class AppSettingsStore {
  AppSettingsStore(this.store);
  final LocalStore store;
  static const key = 'auring.settings.v1';
  Future<AppSettings> load() async {
    try {
      return AppSettings.fromJson(
        jsonDecode(await store.read(key) ?? '{}') as Map<String, dynamic>,
      );
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> save(AppSettings settings) =>
      store.write(key, jsonEncode(settings));
}
