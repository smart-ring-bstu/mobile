import 'package:flutter/material.dart';

import '../../core/models/family_member.dart';
import 'family_controller.dart';
import 'member_stats_screen.dart';
import 'ring_status_text.dart';

/// The family section: every member of the shared account with a short
/// status of their ring. Members are shown in the account's own order and are
/// never sorted or compared by their health values.
class FamilyScreen extends StatelessWidget {
  final FamilyController family;

  const FamilyScreen({super.key, required this.family});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Семья')),
      body: ListenableBuilder(
        listenable: family,
        builder: (context, _) {
          final members = family.members;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Участников: ${members.length}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 12),
              for (final member in members) _buildMemberCard(context, member),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMemberCard(BuildContext context, FamilyMember member) {
    final isSelected = member.id == family.selectedMemberId;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE5E9FF),
          child: Icon(
            Icons.person,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          member.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${member.relation}\n${ringStatusText(member.ring)}'),
        isThreeLine: true,
        trailing: isSelected
            ? const Chip(label: Text('Текущий'))
            : TextButton(
                onPressed: () {
                  family.selectMember(member.id);
                  Navigator.of(context).pop();
                },
                child: const Text('Выбрать'),
              ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  MemberStatsScreen(family: family, memberId: member.id),
            ),
          );
        },
      ),
    );
  }
}
