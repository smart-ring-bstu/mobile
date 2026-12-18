import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../../core/widgets/components.dart';
import '../../app/routes.dart';

List<(String, String, IconData)> _articles(AppStrings s) => [
  (s.articleGuide, s.articleGuideBody, Icons.show_chart),
  (s.articleFamily, s.articleFamilyBody, Icons.groups_outlined),
  (s.articleSetup, s.articleSetupBody, Icons.watch_outlined),
  (s.articleCare, s.articleCareBody, Icons.battery_charging_full),
];

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          s.discoverTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 22),
        AppSectionTitle(title: s.discoverBlog),
        const SizedBox(height: 12),
        for (final (i, article) in _articles(s).indexed)
          AppCard(
            padding: EdgeInsets.zero,
            child: AppTile(
              leading: Icon(article.$3),
              title: article.$1,
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.article, arguments: i),
            ),
          ),
      ],
    );
  }
}

class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context), articles = _articles(s);
    final article = articles[index.clamp(0, articles.length - 1)];
    return Scaffold(
      appBar: AppBar(title: Text(s.discoverTitle)),
      body: AppPage(
        child: ListView(
          children: [
            Text(article.$1, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 22),
            Text(article.$2, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
