import 'package:flutter/material.dart';

import '../core/data/family_repository.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/family/family_controller.dart';
import '../features/ring/ring_simulator.dart';
import '../core/data/local_store.dart';
import '../core/data/app_settings_store.dart';
import '../core/data/mock_family.dart';
import 'app_shell.dart';
import 'app_settings_controller.dart';
import 'routes.dart';

import '../l10n/generated/app_strings.dart';
import 'theme.dart';
import 'session.dart';

class SmartRingApp extends StatefulWidget {
  const SmartRingApp({
    super.key,
    this.session,
    this.settings,
    this.family,
    this.simulator,
    this.storageError = false,
    this.repository,
    this.onClosed,
  });
  final Future<void> Function()? onClosed;
  final Session? session;
  final AppSettingsController? settings;
  final FamilyController? family;
  final RingSimulator? simulator;
  final bool storageError;
  final FamilyRepository? repository;
  @override
  State<SmartRingApp> createState() => _SmartRingAppState();
}

class _SmartRingAppState extends State<SmartRingApp> {
  late final AppLifecycleListener lifecycle;
  late final settings =
      widget.settings ??
      widget.session ??
      AppSettingsController(AppSettingsStore(MemoryLocalStore()));
  late final family = widget.family ?? widget.session?.family ?? _demo();
  FamilyController _demo() {
    final demo = MockFamily(DateTime.now());
    return FamilyController(
      account: demo.account,
      measurements: demo.measurements,
    );
  }

  final messenger = GlobalKey<ScaffoldMessengerState>();
  void syncSimulator() {
    if (settings.signedIn) {
      widget.simulator?.start();
    } else {
      widget.simulator?.stop();
    }
  }

  void flush() {
    widget.repository?.save();
  }

  @override
  void initState() {
    super.initState();
    settings.addListener(syncSimulator);
    syncSimulator();
    if (widget.storageError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final state = messenger.currentState;
        if (state != null) {
          state.showSnackBar(
            SnackBar(content: Text(AppStrings.of(state.context).errorStorage)),
          );
        }
      });
    }
    lifecycle = AppLifecycleListener(
      onHide: flush,
      onPause: flush,
      onDetach: flush,
    );
  }

  @override
  void dispose() {
    lifecycle.dispose();
    settings.removeListener(syncSimulator);
    widget.simulator?.dispose();
    final close = widget.onClosed;
    final flushed = widget.repository?.dispose();
    if (close != null) {
      (flushed ?? Future<void>.value()).whenComplete(close);
    }
    family.dispose();
    settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SessionScope(
      session: settings,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => MaterialApp(
          scaffoldMessengerKey: messenger,
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) {
            final s = AppStrings.of(context);
            family.language = s.localeName;
            return s.appTitle;
          },
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: AppStrings.localizationsDelegates,
          localeListResolutionCallback: (locales, supported) {
            for (final preferred in locales ?? const <Locale>[]) {
              for (final l in supported) {
                if (l.languageCode == preferred.languageCode) return l;
              }
            }
            return const Locale('en');
          },
          builder: (context, child) =>
              Localizations.localeOf(context).languageCode == 'ar'
              ? Theme(
                  data: Theme.of(context).copyWith(
                    textTheme: Theme.of(context).textTheme
                        .apply(fontFamily: 'AuringArabic'),
                  ),
                  child: child!,
                )
              : child!,
          onGenerateRoute: (route) => appRoute(route, settings, family),
          home: settings.signedIn
              ? AppShell(settings: settings, family: family)
              : WelcomeScreen(settings: settings, family: family),
        ),
      ),
    );
  }
}
