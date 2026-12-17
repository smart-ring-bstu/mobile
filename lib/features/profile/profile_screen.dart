import 'package:flutter/material.dart';

import '../../core/models/family_member.dart';
import '../auth/login_screen.dart';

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
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Выход из аккаунта'),
        content: const Text('Вы точно хотите выйти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Нет'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
            ),
            child: const Text('Да'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ring = member.ring;
    final battery = ring?.batteryLevel;
    final pulse = this.pulse;
    final connection = ring == null
        ? 'Нет кольца'
        : (ring.isConnected ? 'Подключено' : 'Отключено');

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Профиль участника',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        CircleAvatar(
          radius: 42,
          backgroundColor: const Color(0xFFE5E9FF),
          child: Icon(
            Icons.person,
            size: 45,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            member.name,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Center(
          child: Text(
            member.relation,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
        const SizedBox(height: 24),
        _buildProfileItem(
          Icons.favorite,
          'Текущий пульс',
          pulse == null ? '—' : '$pulse уд/мин',
        ),
        _buildProfileItem(
          Icons.battery_charging_full,
          'Заряд кольца',
          battery == null ? '—' : '$battery%',
        ),
        _buildProfileItem(
          Icons.bluetooth,
          'Состояние кольца',
          connection,
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onShowSettings,
          icon: const Icon(Icons.settings),
          label: const Text('Настройки'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => _confirmAndLogout(context),
          icon: const Icon(Icons.logout),
          label: const Text('Выйти из аккаунта'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFD32F2F),
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileItem(
    IconData icon,
    String title,
    String value,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      minVerticalPadding: 14,
    );
  }
}