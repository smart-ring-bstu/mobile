import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/app/theme.dart';
import 'package:smart_ring/core/widgets/components.dart';
import 'package:smart_ring/core/widgets/info_card.dart';
import 'package:smart_ring/core/widgets/placeholder_page.dart';

void main() {
  testWidgets('M1 tokens, gradients, cards, buttons and page width', (t) async {
    for (final theme in [lightTheme, darkTheme]) {
      final c = AppColors(theme.brightness);
      expect(theme.colorScheme.primary, c.primary);
      expect(theme.colorScheme.surface, c.surface);
      expect(theme.scaffoldBackgroundColor, c.background);
      expect(theme.navigationBarTheme.height, 70);
      expect(theme.extension<AppGradients>()!.warm.colors, [c.rose, c.peach]);
      expect(theme.textTheme.headlineMedium!.fontWeight, FontWeight.w700);
      await t.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: AppPage(
              padding: EdgeInsets.zero,
              child: ListView(
                children: [
                  const InfoCard(
                    icon: Icons.favorite,
                    title: 'Title',
                    value: '72',
                    subtitle: 'Pulse',
                    iconColor: Colors.red,
                  ),
                  const PlaceholderPage(
                    icon: Icons.help,
                    title: 'Empty',
                    description: '...',
                  ),
                  for (final variant in AppButtonVariant.values)
                    AppButton(label: 'Go', variant: variant, onPressed: () {}),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.getSize(find.byType(ListView)).width, 620);
      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(find.byType(AppCard), findsOneWidget);
    }
  });
}
