import '../../core/models/monitoring_profile.dart';
import 'family_controller.dart';
import '../../core/models/ring_device.dart';
import '../../l10n/generated/app_strings.dart';

String ringStatusText(AppStrings s, RingDevice? ring) => ring == null
    ? s.noRing
    : '${ring.isConnected ? s.connected : s.disconnected} · ${ring.batteryLevel}%';
String sensorStatusText(AppStrings s, RingSensorStatus status) =>
    switch (status) {
      RingSensorStatus.ready => s.ready,
      RingSensorStatus.error => s.sensorError,
      _ => s.unknown,
    };
String roleText(AppStrings s, String role) => switch (role) {
  'owner' || 'Владелец аккаунта' => s.owner,
  'mother' => s.mother,
  'son' => s.son,
  'father' => s.father,
  'daughter' => s.daughter,
  'other' || 'Член семьи' => s.other,
  'husband' => s.familyRoleHusband,
  'wife' => s.familyRoleWife,
  'grandmother' => s.familyRoleGrandmother,
  'grandfather' => s.familyRoleGrandfather,
  'brother' => s.familyRoleBrother,
  'sister' => s.familyRoleSister,
  _ => role,
};

String signalText(AppStrings s, FamilyController family, String id) {
  final status = switch (family.signalFor(id)) {
    PulseSignal.bluetoothLost => s.bluetoothLost,
    PulseSignal.notWorn => s.notWorn,
    PulseSignal.missing => s.noPulse,
    PulseSignal.above => s.aboveRange,
    PulseSignal.below => s.belowRange,
    PulseSignal.transmitting => s.transmitting,
  };
  return family.hasInternet(id) ? status : '$status · ${s.noInternet}';
}
