import '../../l10n/generated/app_strings.dart';
import '../family/ring_status_text.dart';
import '../../app/session.dart';

import 'package:flutter/material.dart';

import '../../core/models/family_member.dart';
import '../../app/routes.dart';

class ProfileScreen extends StatelessWidget {
  final FamilyMember member;
  final int? pulse;
  final VoidCallback onShowSettings;

  const ProfileScreen({
    super.key,
    required this.member,
    required this.pulse,
    required this.onShowSettings,
  });

  Future<void> _confirmAndLogout(BuildContext context) async {
    final s = AppStrings.of(context);
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.logoutTitle),
        content: Text(s.logoutPrompt),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.no),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: Text(s.yes),
          ),
        ],
      ),
    );

    if (shouldLogout == true && context.mounted) {
      await SessionScope.of(context)?.update(signedIn: false);
      if (!context.mounted) return;
      Navigator.popUntil(context, (r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        OutlinedButton(
          onPressed: () => Navigator.pushNamed(
            context,
            AppRoutes.measurements,
            arguments: member.id,
          ),
          child: Text(s.profileMeasurements),
        ),
        Text(s.demo),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(member.name.characters.first)),
            title: Text(member.name),
            subtitle: Text(roleText(s, member.relation)),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.favorite),
            title: Text(s.pulse),
            subtitle: Text('${pulse ?? '—'} ${s.unit}'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.watch_outlined),
            title: Text(s.ring),
            subtitle: Text(ringStatusText(s, member.ring)),
          ),
        ),
        OutlinedButton.icon(
          onPressed: onShowSettings,
          icon: const Icon(Icons.settings),
          label: Text(s.settings),
        ),
        FilledButton.icon(
          onPressed: () => _confirmAndLogout(context),
          icon: const Icon(Icons.logout),
          label: Text(s.logout),
        ),
      ],
    );
  }
}
