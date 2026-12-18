import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../family/family_controller.dart';
import '../history/history_screen.dart';

class MemberStatsScreen extends StatelessWidget {
  const MemberStatsScreen({
    super.key,
    required this.family,
    required this.memberId,
  });
  final FamilyController family;
  final String memberId;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppStrings.of(context).stats)),
    body: PulseReport(
      family: family,
      memberId: memberId,
      kind: ReportKind.member,
    ),
  );
}
