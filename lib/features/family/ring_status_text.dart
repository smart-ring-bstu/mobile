import '../../core/models/ring_device.dart';

/// A short line about a member's ring, for example "Подключено · 85%".
String ringStatusText(RingDevice? ring) {
  if (ring == null) return 'Нет кольца';

  final connection = ring.isConnected ? 'Подключено' : 'Отключено';
  return '$connection · ${ring.batteryLevel}%';
}

String sensorStatusText(RingSensorStatus status) {
  return switch (status) {
    RingSensorStatus.ready => 'Датчик работает',
    RingSensorStatus.error => 'Ошибка датчика',
    RingSensorStatus.unknown => 'Нет данных',
  };
}
