import 'monitoring_panel.dart';

import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../family/family_controller.dart';

import 'dart:math';

import 'package:intl/intl.dart';

import '../family/ring_status_text.dart';

class RingScreen extends StatelessWidget {
  const RingScreen({super.key, required this.family, this.memberId});
  final FamilyController family;
  final String? memberId;
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.ring)),
      body: ListenableBuilder(
        listenable: family,
        builder: (context, _) {
          final id = memberId ?? family.selectedMemberId;
          final member = family.memberById(id), ring = member.ring;
          if (ring == null) {
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(s.noRing),
                BindingPanel(family: family, id: id),
              ],
            );
          }
          final online = ring.isConnected, busy = family.isSyncing(id);
          void toggle() => family.setConnection(id, !online);
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.watch_outlined,
                        size: 38,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      Text(
                        '${s.appTitle} · ${member.name}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(s.testMode),
                      const SizedBox(height: 16),
                      Text(ringStatusText(s, ring)),
                      Text(signalText(s, family, id)),
                      LinearProgressIndicator(
                        value: ring.batteryLevel / 100,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      if (ring.batteryLevel <= 20)
                        Text(
                          s.low,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(sensorStatusText(s, ring.sensorStatus)),
                      Text(
                        s.ringSyncedAt(
                          DateFormat.Md(s.localeName)
                              .add_Hms()
                              .format(ring.lastSyncAt.toLocal()),
                        ),
                      ),
                      Text(
                        '${s.pulse} · ${family.currentPulse(id) ?? '—'} ${s.unit}',
                      ),
                    ],
                  ),
                ),
              ),
              if (!online) Text(s.offline),
              FilledButton(
                onPressed: ring.batteryLevel == 0 ? null : toggle,
                child: Text(online ? s.disconnect : s.connect),
              ),
              OutlinedButton(
                onPressed: online && !busy
                    ? () => family.synchronize(id)
                    : null,
                child: Text(busy ? s.syncing : s.sync),
              ),
              OutlinedButton(
                onPressed: family.canMeasure(id)
                    ? () {
                        final last = family.currentPulse(id) ?? 72;
                        family.recordMeasurement(
                          id,
                          (last + Random().nextInt(11) - 5).clamp(55, 95),
                        );
                      }
                    : null,
                child: Text(s.generate),
              ),
              TextButton(
                onPressed: ring.batteryLevel == 0 ? null : toggle,
                child: Text(online ? s.lost : s.restore),
              ),
              TextButton(
                onPressed: ring.batteryLevel < 100
                    ? () => family.changeBattery(id, 10)
                    : null,
                child: Text('${s.charge} +10%'),
              ),
              BindingPanel(family: family, id: id),
              MonitoringPanel(family: family, id: id, controls: true),
            ],
          );
        },
      ),
    );
  }
}
