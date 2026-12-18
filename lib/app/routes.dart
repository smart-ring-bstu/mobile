import 'package:flutter/material.dart';

import '../features/family/family_controller.dart';
import '../features/family/add_member_screen.dart';
import '../features/family/member_stats_screen.dart';
import '../features/history/history_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/ring/ring_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/language_screen.dart';
import '../features/discover/discover_screen.dart';
import '../core/widgets/app_page.dart';
import '../l10n/generated/app_strings.dart';
import 'app_settings_controller.dart';

abstract final class AppRoutes {
  static const settings = '/settings',
      language = '/language',
      ring = '/ring',
      profile = '/profile',
      addMember = '/addMember',
      memberStats = '/memberStats',
      measurements = '/measurements',
      article = '/article';
}

Route<void>? appRoute(
  RouteSettings route,
  AppSettingsController settings,
  FamilyController family,
) {
  final id = route.arguments is String
      ? route.arguments as String
      : family.selectedMemberId;
  WidgetBuilder? builder = switch (route.name) {
    AppRoutes.settings => (_) => SettingsScreen(settings: settings),
    AppRoutes.language => (_) => LanguageScreen(settings: settings),
    AppRoutes.ring => (_) => RingScreen(family: family, memberId: id),
    AppRoutes.profile => (context) => Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(context).profileTitle)),
      body: AppPage(
        padding: EdgeInsets.zero,
        child: ListenableBuilder(
          listenable: family,
          builder: (context, _) => ProfileScreen(
            member: family.memberById(id),
            pulse: family.latestMeasurementOf(id)?.bpm,
            onShowSettings: () =>
                Navigator.pushNamed(context, AppRoutes.settings),
          ),
        ),
      ),
    ),
    AppRoutes.addMember => (_) => AddMemberScreen(family: family),
    AppRoutes.memberStats => (_) => MemberStatsScreen(
      family: family,
      memberId: id,
    ),
    AppRoutes.measurements => (_) => MeasurementsRoute(
      family: family,
      memberId: id,
    ),
    AppRoutes.article => (_) => ArticleScreen(
      index: route.arguments as int? ?? 0,
    ),
    _ => null,
  };
  return builder == null
      ? null
      : MaterialPageRoute<void>(settings: route, builder: builder);
}
