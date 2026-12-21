import '../ring/monitoring_panel.dart';

import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../family/family_controller.dart';

import 'package:intl/intl.dart';

import '../../core/models/measurement_period.dart';
import '../../core/widgets/trend_chart.dart';
import '../family/ring_status_text.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.family,
    this.memberId,
    this.initialPeriod = MeasurementPeriod.day,
  });
  final FamilyController family;
  final String? memberId;
  final MeasurementPeriod initialPeriod;
  @override
  Widget build(BuildContext context) => PulseReport(
    family: family,
    memberId: memberId,
    initialPeriod: initialPeriod,
  );
}

class MeasurementsRoute extends StatelessWidget {
  const MeasurementsRoute({
    super.key,
    required this.family,
    required this.memberId,
    this.period = MeasurementPeriod.day,
  });
  final FamilyController family;
  final String memberId;
  final MeasurementPeriod period;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(family.memberById(memberId).name)),
    body: HistoryScreen(
      family: family,
      memberId: memberId,
      initialPeriod: period,
    ),
  );
}

enum ReportKind { history, insights, member }

class PulseReport extends StatefulWidget {
  const PulseReport({
    super.key,
    required this.family,
    this.memberId,
    this.kind = ReportKind.history,
    this.initialPeriod = MeasurementPeriod.day,
  });
  final FamilyController family;
  final String? memberId;
  final ReportKind kind;
  final MeasurementPeriod initialPeriod;
  @override
  State<PulseReport> createState() => _PulseReportState();
}

class _PulseReportState extends State<PulseReport> {
  late MeasurementPeriod period = widget.initialPeriod;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.family,
    builder: (context, _) {
      final s = AppStrings.of(context),
          theme = Theme.of(context),
          family = widget.family;
      final id = widget.memberId ?? family.selectedMemberId;
      final member = family.memberById(id), ring = member.ring;
      final stats = family.statsFor(id, period: period),
          rows = family.measurementsInPeriod(id, period);
      final history = widget.kind == ReportKind.history,
          personal = widget.kind == ReportKind.member;
      final fmt = DateFormat.Md(s.localeName).add_Hm();
      final range = stats == null ? '—' : s.insightsRange(stats.min, stats.max);
      Widget metric(String name, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
      final header = <Widget>[
        if (personal) ...[
          Center(
            child: CircleAvatar(
              radius: 32,
              child: Text(
                member.name.characters.first,
                style: theme.textTheme.headlineSmall,
              ),
            ),
          ),
          Center(
            child: Text(member.name, style: theme.textTheme.headlineSmall),
          ),
          Center(child: Text(roleText(s, member.relation))),
        ] else ...[
          Text(
            history ? s.history : s.insights,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(member.name),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            s.demo,
            style: TextStyle(color: theme.colorScheme.secondary),
          ),
        ),
        if (!history)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (personal)
                    Wrap(
                      spacing: 24,
                      children: [
                        metric(s.pulse, '${family.currentPulse(id) ?? '—'}'),
                        metric(
                          s.battery,
                          ring == null ? '—' : '${ring.batteryLevel}%',
                        ),
                      ],
                    ),
                  Text(ringStatusText(s, ring)),
                  if (ring != null) Text(signalText(s, family, id)),
                  if (ring != null)
                    Text(
                      personal
                          ? sensorStatusText(s, ring.sensorStatus)
                          : family.isSyncing(id)
                          ? s.syncing
                          : '${s.syncTime} · ${fmt.format(ring.lastSyncAt.toLocal())}',
                    ),
                ],
              ),
            ),
          ),
        Wrap(
          spacing: 8,
          children: [
            for (final p in MeasurementPeriod.values)
              ChoiceChip(
                showCheckmark: false,
                label: Text([s.today, s.week, s.month][p.index]),
                selected: p == period,
                onSelected: (_) => setState(() => period = p),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (stats == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(s.empty),
            ),
          )
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  metric(s.mean, s.homeHeartRateValue(stats.average.round())),
                  const SizedBox(height: 12),
                  Semantics(
                    label: s.semanticsChart,
                    hint: s.measurementsChartHint,
                    child: TrendChart(
                      key: ValueKey((id, period)),
                      points: [
                        for (final row in rows)
                          ChartPoint(time: row.measuredAt, value: row.bpm),
                      ],
                      emptyLabel: s.empty,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 24,
                    children: [
                      metric(s.range, range),
                      metric(
                        s.count,
                        NumberFormat.decimalPattern(s.localeName)
                            .format(stats.count),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (!personal && !history)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                stats.count < 2 ? s.single : '${s.summary} $range ${s.unit}.',
              ),
            ),
          if (history) Text(s.recent, style: theme.textTheme.titleMedium),
        ],
        if (personal && id != family.selectedMemberId)
          OutlinedButton(
            onPressed: () => family.selectMember(id),
            child: Text(s.select),
          ),
        if (!history)
          FilledButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => MeasurementsRoute(
                  family: family,
                  memberId: id,
                  period: period,
                ),
              ),
            ),
            child: Text(s.history),
          ),
        if (!history && !personal) MonitoringPanel(family: family, id: id),
        if (personal) BindingPanel(family: family, id: id),
      ];
      return ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: header.length + (history ? rows.length : 0),
        itemBuilder: (context, i) {
          if (i < header.length) return header[i];
          final row = rows[i - header.length];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text(fmt.format(row.measuredAt.toLocal())),
                  Text(
                    '${row.bpm} ${s.unit}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
