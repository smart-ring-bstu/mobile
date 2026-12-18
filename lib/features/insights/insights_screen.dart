import 'package:flutter/material.dart';

import '../family/family_controller.dart';
import '../history/history_screen.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.family});
  final FamilyController family;

  @override
  Widget build(BuildContext context) =>
      PulseReport(family: family, kind: ReportKind.insights);
}
