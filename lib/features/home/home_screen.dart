import 'package:flutter/material.dart';

import '../../core/data/mock_family.dart';
import '../../core/models/family_member.dart';
import '../../core/models/heart_rate_measurement.dart';
import '../../core/models/ring_device.dart';
import '../../core/widgets/info_card.dart';
import '../family/family_controller.dart';
import '../family/family_screen.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';
import '../ring/ring_screen.dart';
import 'widgets/member_selector.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedTab = 0;

  late final FamilyController _family = _createFamily();

  static FamilyController _createFamily() {
    final mock = MockFamily(DateTime.now());
    return FamilyController(
      account: mock.account,
      measurements: mock.measurements,
    );
  }

  @override
  void dispose() {
    _family.dispose();
    super.dispose();
  }

  String _formattedLastUpdated(DateTime? time) {
    if (time == null) return '—';

    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  void _selectTab(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  void _selectMember(String? memberId) {
    if (memberId == null) return;
    _family.selectMember(memberId);
  }

  void _openFamily() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FamilyScreen(family: _family),
      ),
    );
  }

  void _toggleConnection() {
    final isConnected = _family.toggleConnection(_family.selectedMemberId);
    if (isConnected == null) return;

    _showMessage(
      isConnected
          ? 'Кольцо подключено'
          : 'Кольцо отключено',
    );
  }

  void _updateMeasurements() {
    final bpm = 65 + DateTime.now().second % 35;
    if (_family.recordMeasurement(_family.selectedMemberId, bpm)) {
      _showMessage('Показатели обновлены');
    }
  }

  Future<void> _synchronize() async {
    final memberId = _family.selectedMemberId;
    final finished = await _family.synchronize(memberId);

    if (!mounted) return;
    if (finished && _family.selectedMemberId == memberId) {
      _showMessage('Синхронизация завершена');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds the screen every time the family controller changes.
    return ListenableBuilder(
      listenable: _family,
      builder: (context, _) => _buildScaffold(),
    );
  }

  Widget _buildScaffold() {
    final member = _family.selectedMember;
    final ring = member.ring;
    final measurement = _family.latestMeasurementOf(member.id);

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTab,
          children: [
            _buildHomePage(member, measurement),
            HistoryScreen(
              member: member,
              history: _family.historyFor(member.id),
            ),
            RingScreen(
              isConnected: ring?.isConnected ?? false,
              onToggleConnection: ring == null ? null : _toggleConnection,
              onUpdateMeasurements: _updateMeasurements,
            ),
            ProfileScreen(
              member: member,
              pulse: measurement?.bpm,
              onShowSettings: () {
                _showMessage('Настройки будут добавлены позднее');
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Главная',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'История',
          ),
          NavigationDestination(
            icon: Icon(Icons.watch_outlined),
            selectedIcon: Icon(Icons.watch),
            label: 'Кольцо',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }

  Widget _buildHomePage(
    FamilyMember member,
    HeartRateMeasurement? measurement,
  ) {
    final lastUpdated = _family.lastUpdatedOf(member.id);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/auring-logo.jpg',
                        width: 24,
                        height: 24,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'AURING',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                const Text(
                  'Главная',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            CircleAvatar(
              radius: 23,
              backgroundColor: const Color(0xFFE5E9FF),
              child: Icon(
                Icons.notifications_none,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        MemberSelector(
          member: member,
          familyMembers: _family.members,
          selectedMemberId: _family.selectedMemberId,
          onChanged: _selectMember,
        ),

        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _openFamily,
            icon: const Icon(Icons.groups),
            label: const Text('Вся семья'),
          ),
        ),

        const SizedBox(height: 8),

        _buildHeartRateCard(measurement?.bpm),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _buildBatteryCard(member),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildConnectionCard(member.ring),
            ),
          ],
        ),

        const SizedBox(height: 16),

        _buildSyncCard(member),

        const SizedBox(height: 24),

        const Text(
          'Быстрые действия',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon: Icons.show_chart,
                title: 'История',
                onTap: () => _selectTab(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildActionButton(
                icon: Icons.watch,
                title: 'Управление',
                onTap: () => _selectTab(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildActionButton(
                icon: Icons.person,
                title: 'Профиль',
                onTap: () => _selectTab(3),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        OutlinedButton.icon(
          onPressed: _updateMeasurements,
          icon: const Icon(Icons.refresh),
          label: const Text('Обновить тестовые показатели'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),

        const SizedBox(height: 12),

        Center(
          child: Text(
            'Последнее обновление: ${_formattedLastUpdated(lastUpdated)}',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeartRateCard(int? pulse) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF5267D8),
            Color(0xFF7889ED),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.favorite,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 8),
              const Text(
                'Текущий пульс',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'BPM',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                pulse?.toString() ?? '—',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 58,
                  height: 1,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 8, left: 8),
                child: Text(
                  'уд/мин',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Тестовое значение пульса',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBatteryCard(FamilyMember member) {
    final battery = member.ring?.batteryLevel;
    return InfoCard(
      icon: Icons.battery_charging_full,
      title: 'Заряд кольца',
      value: battery == null ? '—' : '$battery%',
      subtitle: 'Уровень заряда',
      iconColor: Colors.green,
    );
  }

  Widget _buildConnectionCard(RingDevice? ring) {
    final isConnected = ring?.isConnected ?? false;
    final status = ring == null
        ? 'Нет кольца'
        : (isConnected ? 'Подключено' : 'Отключено');
    return InfoCard(
      icon: isConnected
          ? Icons.bluetooth_connected
          : Icons.bluetooth_disabled,
      title: 'Подключение',
      value: status,
      subtitle: 'Bluetooth',
      iconColor: isConnected ? Colors.green : Colors.red,
    );
  }

  Widget _buildSyncCard(FamilyMember member) {
    final isSyncing = _family.isSyncing(member.id);
    final hasRing = member.ring != null;
    final Color statusColor = isSyncing
        ? Colors.orange
        : hasRing
            ? Colors.green
            : Colors.red;

    final String statusText = isSyncing
        ? 'Выполняется синхронизация'
        : hasRing
            ? 'Данные синхронизированы'
            : 'Нет кольца';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(
            Icons.sync,
            color: statusColor,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Синхронизация',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  statusText,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: !hasRing || isSyncing ? null : _synchronize,
            icon: const Icon(Icons.refresh),
            tooltip: 'Синхронизировать',
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Icon(
                icon,
                size: 25,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
