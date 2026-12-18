import 'package:flutter/material.dart';

import '../core/models/app_settings.dart';
import '../features/family/family_controller.dart';
import 'app_settings_controller.dart';

class Session extends AppSettingsController {
  Session(AppSettings initial, super.store, this.family)
    : super(initial: initial);
  final FamilyController family;
}

class SessionScope extends InheritedNotifier<AppSettingsController> {
  const SessionScope({
    super.key,
    required AppSettingsController session,
    required super.child,
  }) : super(notifier: session);
  static AppSettingsController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()?.notifier;
}
