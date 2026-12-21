import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../family/family_controller.dart';
import '../../app/theme.dart';
import 'member_stats_screen.dart';
import 'add_member_screen.dart';
import 'ring_status_text.dart';

class FamilyScreen extends StatelessWidget {
  const FamilyScreen({super.key, required this.family});
  final FamilyController family;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: FamilyView(family: family),
  );
}

class FamilyView extends StatelessWidget {
  const FamilyView({super.key, required this.family});
  final FamilyController family;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: family,
    builder: (context, _) {
      final s = AppStrings.of(context);
      final avatars = AppColors.of(context).avatars;
      return ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            s.family,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(s.familyBody),
          Text(s.familyMembersCount(family.members.length)),
          Text(s.demo),
          const SizedBox(height: 17),
          for (final (i, m) in family.members.indexed)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: avatars[i % 3],
                  foregroundColor: ink,
                  child: Text(m.name.characters.first),
                ),
                title: Semantics(
                  label: m.id == family.selectedMemberId
                      ? s.semanticsCurrentProfile
                      : null,
                  child: Text(m.name),
                ),
                subtitle: Text(
                  '${roleText(s, m.relation)} · ${m.ring == null ? s.noRing : signalText(s, family, m.id)}${m.id == family.selectedMemberId ? ' · ${s.current}' : ''}',
                ),
                selected: m.id == family.selectedMemberId,
                onTap: () => family.selectMember(m.id),
                trailing: IconButton(
                  tooltip: '${s.stats} · ${m.name}',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          MemberStatsScreen(family: family, memberId: m.id),
                    ),
                  ),
                ),
              ),
            ),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => AddMemberScreen(family: family),
              ),
            ),
            icon: const Icon(Icons.person_add_alt_1),
            label: Text(s.add),
          ),
        ],
      );
    },
  );
}
