import 'package:flutter/material.dart';

import '../core/data/app_settings_store.dart';
import '../core/models/app_settings.dart';

class AppSettingsController extends ValueNotifier<AppSettings> {
  AppSettingsController(this.store, {AppSettings initial = const AppSettings()})
    : super(initial);
  final AppSettingsStore store;
  ThemeMode get themeMode => value.dark ? ThemeMode.dark : ThemeMode.light;
  Locale? get locale =>
      value.localeTag == null ? null : Locale(value.localeTag!);
  bool get signedIn => value.signedIn;
  String get displayName => value.displayName;
  String get email => value.email;
  Future<void> load() async {
    value = await store.load();
  }

  Future<void> _tail = Future.value();
  Future<void> update({
    bool? dark,
    String? locale,
    bool system = false,
    bool? signedIn,
    String? email,
    String? name,
  }) {
    final next = _tail.then((_) async {
      final prefs = AppSettings(
        dark: dark ?? value.dark,
        localeTag: system ? null : locale ?? value.localeTag,
        signedIn: signedIn ?? value.signedIn,
        email: email ?? value.email,
        displayName: name ?? value.displayName,
      );
      await store.save(prefs);
      value = prefs;
    });
    _tail = next.catchError((Object e) {
      debugPrint('Settings: $e');
    });
    return next;
  }

  Future<void> setDark(bool value) => update(dark: value);
  Future<void> setLocale(Locale? locale) =>
      update(locale: locale?.languageCode, system: locale == null);
  Future<void> signIn({required String name, required String email}) =>
      update(signedIn: true, email: email, name: name);
  Future<void> signOut() => update(signedIn: false);
}
