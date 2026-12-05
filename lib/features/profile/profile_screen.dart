import 'package:flutter/material.dart';

import '../../core/models/family_member.dart';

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
