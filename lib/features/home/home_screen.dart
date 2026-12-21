import 'package:flutter/material.dart';

import '../../app/app_shell.dart';
import '../../app/session.dart';
import '../../app/routes.dart';
import '../../core/widgets/components.dart';
import '../../core/data/mock_family.dart';
import '../../core/data/app_settings_store.dart';
import '../../core/data/local_store.dart';
import '../../core/models/app_settings.dart';
import '../../l10n/generated/app_strings.dart';
import '../family/family_controller.dart';
import '../family/ring_status_text.dart';
import 'widgets/member_selector.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final demo = MockFamily(DateTime.now());
  late final session = Session(
    const AppSettings(),
    AppSettingsStore(MemoryLocalStore()),
    FamilyController(account: demo.account, measurements: demo.measurements),
  );
  @override
  void dispose() {
    session.family.dispose();
    session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AppShell(settings: session, family: session.family);
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.family, required this.select});
  final FamilyController family;
  final ValueChanged<AppTab> select;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: family,
    builder: (context, _) {
      final s = AppStrings.of(context), m = family.selectedMember;
      final bpm = family.currentPulse(m.id), stats = family.statsFor(m.id);
      return ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            s.homeGreeting(m.name),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(s.demo),
          if (family.alertFor(m.id) case final alert? when !alert.complete)
            Semantics(
              liveRegion: true,
              child: ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: Text(alert.high ? s.aboveRange : s.belowRange),
                subtitle: Text(
                  '${s.repeatProgress} · ${alert.repeats.length}/5',
                ),
                onTap: () => select(AppTab.insights),
              ),
            ),
          const SizedBox(height: 16),
          MemberSelector(
            member: m,
            familyMembers: family.members,
            selectedMemberId: m.id,
            onChanged: (id) {
              if (id != null) family.selectMember(id);
            },
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => select(AppTab.family),
              child: Text(s.allFamily),
            ),
          ),
          Card(
            child: InkWell(
              onTap: () => select(AppTab.measurements),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.favorite,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    Text(s.pulse),
                    Text(
                      '${bpm ?? '—'}',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    Text(s.unit),
                    if (family.lastUpdatedOf(m.id) case final time?)
                      Text(
                        s.homeLastUpdated(
                          TimeOfDay.fromDateTime(time.toLocal())
                              .format(context),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.watch_outlined),
              title: Text(s.ring),
              subtitle: Text(
                m.ring == null
                    ? s.noRing
                    : '${signalText(s, family, m.id)} · ${m.ring!.batteryLevel}%',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, AppRoutes.ring),
            ),
          ),
          AppTile(
            title: s.profile,
            leading: const Icon(Icons.person_outline),
            onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
          AppSectionTitle(title: s.homeSummary),
          if (stats != null)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.homeSummaryText(stats.min, stats.max)),
                  Text(s.homeMeasurementsCount(stats.count)),
                  Text(
                    '${s.homeAverage} · ${s.homeHeartRateValue(stats.average.round())}',
                  ),
                ],
              ),
            ),
          FilledButton(
            onPressed: () => select(AppTab.measurements),
            child: Text(s.history),
          ),
        ],
      );
    },
  );
}
