import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../../core/widgets/components.dart';
import '../../app/routes.dart';
import '../../app/app_settings_controller.dart';
import '../../app/theme.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';
import '../family/family_controller.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.settings,
    required this.family,
  });
  final AppSettingsController settings;
  final FamilyController family;
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    void open(Widget screen) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    return Scaffold(
      appBar: AppBar(
        title: const AppBrand(),
        actions: [
          IconButton(
            tooltip: s.language,
            icon: const Icon(Icons.language),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.language),
          ),
        ],
      ),
      body: AppPage(
        child: ListView(
          children: [
            const Center(child: AppRingArt()),
            const SizedBox(height: 22),
            Text(
              s.onboardingMotto,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 22),
            AppButton(
              label: s.onboardingSignIn,
              onPressed: () => open(const LoginScreen()),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: s.authRegister,
              variant: AppButtonVariant.outlined,
              onPressed: () => open(const RegisterScreen()),
            ),
            const SizedBox(height: 22),
            AppCard(
              gradient: Theme.of(context).extension<AppGradients>()!.fresh,
              child: Text(s.commonDemoInfo, style: const TextStyle(color: ink)),
            ),
            AppButton(
              label: s.onboardingOpenDemo,
              variant: AppButtonVariant.text,
              onPressed: () =>
                  settings.signIn(name: family.selectedMember.name, email: ''),
            ),
          ],
        ),
      ),
    );
  }
}
