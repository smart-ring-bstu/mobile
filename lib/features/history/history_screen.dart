import 'package:flutter/material.dart';

import '../../core/widgets/placeholder_page.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      icon: Icons.show_chart,
      title: 'История измерений',
      description:
          'Здесь будет отображаться история измерений пульса и графики за выбранный период.',
    );
  }
}