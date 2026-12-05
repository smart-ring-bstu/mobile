import 'package:flutter/material.dart';

import '../../core/models/family_member.dart';
import '../../core/models/heart_rate_measurement.dart';

/// Shows the pulse history of one family member: the selected profile.
class HistoryScreen extends StatelessWidget {
  final FamilyMember member;

  /// This member's readings only, newest first.
  final List<HeartRateMeasurement> history;

  const HistoryScreen({super.key, required this.member, required this.history});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'История измерений',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          member.name,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
        ),
        const SizedBox(height: 20),
        if (history.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Text('Измерений пока нет', textAlign: TextAlign.center),
          )
        else
          for (final measurement in history)
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.favorite,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text('${measurement.bpm} уд/мин'),
                subtitle: Text(_formatTime(measurement.measuredAt)),
              ),
            ),
      ],
    );
  }

  static String _formatTime(DateTime time) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');

    return '${twoDigits(time.day)}.${twoDigits(time.month)} '
        '${twoDigits(time.hour)}:${twoDigits(time.minute)}';
  }
}
