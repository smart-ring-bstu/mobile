import 'package:flutter/material.dart';

import '../../core/widgets/info_card.dart';

class RingScreen extends StatelessWidget {
  final bool isConnected;
  final VoidCallback? onToggleConnection;
  final VoidCallback onUpdateMeasurements;

  const RingScreen({
    super.key,
    required this.isConnected,
    required this.onToggleConnection,
    required this.onUpdateMeasurements,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Управление кольцом',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        InfoCard(
          icon: Icons.watch,
          title: 'Устройство',
          value: isConnected ? 'Smart Ring' : 'Не подключено',
          subtitle: 'Тестовый режим',
          iconColor: isConnected ? Colors.green : Colors.red,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onToggleConnection,
          icon: Icon(
            isConnected
                ? Icons.bluetooth_disabled
                : Icons.bluetooth_connected,
          ),
          label: Text(
            isConnected
                ? 'Отключить кольцо'
                : 'Подключить кольцо',
          ),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onUpdateMeasurements,
          icon: const Icon(Icons.refresh),
          label: const Text('Сгенерировать тестовые показатели'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ],
    );
  }
}
