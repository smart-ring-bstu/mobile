import 'package:shared_preferences/shared_preferences.dart';

import '../models/family_snapshot.dart';

abstract interface class SnapshotStore implements LocalStore {
  Future<FamilySnapshot?> loadFamily();
  Future<void> saveFamily(FamilySnapshot snapshot);
}

abstract interface class LocalStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class MemoryLocalStore implements LocalStore {
  final _data = <String, String>{};
  @override
  Future<String?> read(String key) async => _data[key];
  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _data.remove(key);
  }
}

class SharedPreferencesLocalStore implements LocalStore {
  final _prefs = SharedPreferencesAsync();
  @override
  Future<String?> read(String key) => _prefs.getString(key);
  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);
  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
