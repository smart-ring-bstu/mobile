import 'components.dart';

import 'package:flutter/material.dart';

class PlaceholderPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const PlaceholderPage({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) =>
      AppEmptyState(icon: icon, title: title, message: description);
}
