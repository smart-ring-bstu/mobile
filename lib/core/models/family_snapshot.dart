import 'monitoring_profile.dart';
import 'family_account.dart';
import 'heart_rate_measurement.dart';
import 'json_fields.dart';

class FamilySnapshot {
  const FamilySnapshot({
    required this.account,
    required this.measurements,
    this.selectedMemberId,
    this.schemaVersion = 1,
    this.monitoring = const {},
  });
  final int schemaVersion;
  final Map<String, MonitoringProfile> monitoring;
  final FamilyAccount account;
  final Map<String, List<HeartRateMeasurement>> measurements;
  final String? selectedMemberId;
  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'monitoring': monitoring.map((id, v) => MapEntry(id, v.toJson())),
    'account': account.toJson(),
    'selectedMemberId': selectedMemberId,
    'measurements': measurements.map(
      (id, list) => MapEntry(id, list.map((v) => v.toJson()).toList()),
    ),
  };
  factory FamilySnapshot.fromJson(Map<String, dynamic> j) {
    if (j['schemaVersion'] != 1) throw const FormatException('schemaVersion');
    final account = FamilyAccount.fromJson(
      j['account'] as Map<String, dynamic>,
    );
    final data = j['measurements'] as Map<String, dynamic>;
    return FamilySnapshot(
      account: account,
      monitoring: MonitoringProfile.decode(j['monitoring']),
      selectedMemberId:
          account.members.any((v) => v.id == j['selectedMemberId'])
          ? j['selectedMemberId'] as String
          : account.ownerId,
      measurements: {
        for (final v in account.members)
          v.id: records(
            data[v.id],
            (row) => HeartRateMeasurement.fromJson({'memberId': v.id, ...row}),
          ).where((r) => r.memberId == v.id).toList(),
      },
    );
  }
}
