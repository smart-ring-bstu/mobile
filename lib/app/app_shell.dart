import 'package:flutter/material.dart';

import '../l10n/generated/app_strings.dart';
import '../core/widgets/components.dart';
import '../features/family/family_controller.dart';
import '../features/family/family_screen.dart';
import '../features/history/history_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/home/home_screen.dart';
import '../features/discover/discover_screen.dart';
import 'app_settings_controller.dart';
import 'routes.dart';

enum AppTab { home, measurements, insights, family, discover }

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.settings,
    required this.family,
    this.initialTab = AppTab.home,
  });
  final AppSettingsController settings;
  final FamilyController family;
  final AppTab initialTab;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late AppTab tab = widget.initialTab;
  void select(AppTab value) => setState(() => tab = value);
  @override
  Widget build(BuildContext context) {
    final family = widget.family, s = AppStrings.of(context);
    final compact =
        MediaQuery.sizeOf(context).width < 390 ||
        MediaQuery.textScalerOf(context).scale(10) > 13;
    final labels = [
      s.navHome,
      s.navMeasurements,
      s.navInsights,
      s.navFamily,
      s.navDiscover,
    ];
    const icons = [
      Icons.home_outlined,
      Icons.show_chart,
      Icons.insights,
      Icons.groups_outlined,
      Icons.auto_stories_outlined,
    ];
    return Scaffold(
      appBar: AppBar(
        title: AppBrand(compact: compact),
        actions: [
          if (tab == AppTab.family)
            IconButton(
              tooltip: s.familyAdd,
              icon: const Icon(Icons.person_add_alt_1),
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.addMember),
            ),
          IconButton(
            tooltip: s.settingsButton,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: AppPage(
          padding: EdgeInsets.zero,
          child: IndexedStack(
            index: tab.index,
            children: [
              HomePage(family: family, select: select),
              HistoryScreen(family: family),
              InsightsScreen(family: family),
              FamilyView(family: family),
              const DiscoverScreen(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab.index,
        onDestinationSelected: (i) => select(AppTab.values[i]),
        labelBehavior: compact
            ? NavigationDestinationLabelBehavior.alwaysHide
            : NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (var i = 0; i < labels.length; i++)
            NavigationDestination(
              icon: Icon(icons[i]),
              label: labels[i],
              tooltip: labels[i],
            ),
        ],
      ),
    );
  }
}
