import 'package:flutter/material.dart';

import '../../core/models/heart_rate_measurement.dart';
import '../../core/models/ring_device.dart';
import '../../core/widgets/info_card.dart';
import 'family_controller.dart';
import 'ring_status_text.dart';

/// One member's own statistics. Every number here comes from this member's
/// readings only; nothing is compared with other members.
class MemberStatsScreen extends StatelessWidget {
  final FamilyController family;
  final String memberId;

  const MemberStatsScreen({
    super.key,
    required this.family,
    required this.memberId,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: family,
      builder: (context, _) {
        final member = family.memberById(memberId);
        final ring = member.ring;
        final history = family.historyFor(memberId);
        final isSelected = family.selectedMemberId == memberId;

        return Scaffold(
          appBar: AppBar(title: Text(member.name)),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                member.relation,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InfoCard(
                      icon: Icons.favorite,
                      title: 'Пульс',
                      value: history.isEmpty ? '—' : '${history.first.bpm}',
                      subtitle: 'Последнее измерение',
                      iconColor: Colors.red,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InfoCard(
                      icon: Icons.watch,
                      title: 'Кольцо',
                      value: ringStatusText(ring),
                      // A ring that is off sends nothing, so its sensor
                      // status is unknown.
                      subtitle: ring == null
                          ? 'Не привязано'
                          : ring.isConnected
                          ? sensorStatusText(ring.sensorStatus)
                          : sensorStatusText(RingSensorStatus.unknown),
                      iconColor: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Статистика пульса',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (history.isEmpty)
                const Text('Измерений пока нет')
              else
                ..._buildStats(history),
              if (!isSelected) ...[
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => family.selectMember(memberId),
                  child: const Text('Сделать текущим профилем'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildStats(List<HeartRateMeasurement> history) {
    final values = history.map((measurement) => measurement.bpm).toList();
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    final average = values.reduce((a, b) => a + b) / values.length;

    return [
      _statRow('Измерений', '${values.length}'),
      _statRow('Минимум', '$min уд/мин'),
      _statRow('Среднее', '${average.round()} уд/мин'),
      _statRow('Максимум', '$max уд/мин'),
    ];
  }

  Widget _statRow(String label, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
