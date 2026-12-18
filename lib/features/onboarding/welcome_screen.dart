import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../../core/widgets/components.dart';
import '../../app/routes.dart';
import '../../app/app_settings_controller.dart';
import '../../app/theme.dart';
import 'identity_screen.dart';
import '../family/family_controller.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.settings,
    required this.family,
  });
  final AppSettingsController settings;
  final FamilyController family;
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _busy = false;

  Future<void> _save(Future<void> Function() action, String message) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final settings = widget.settings;
    final dark = settings.value.dark;
    final name = widget.family.selectedMember.name;
    void open(Widget screen) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(fit: BoxFit.scaleDown, child: AppBrand()),
        actions: [
          IconButton(
            tooltip: dark ? s.settingsLight : s.settingsDark,
            icon: Icon(
              dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: _busy
                ? null
                : () => _save(
                    () => settings.setDark(!dark),
                    '${s.settingsAppearance} · ${s.commonRetry}',
                  ),
          ),
          IconButton(
            tooltip: s.language,
            icon: const Icon(Icons.language),
            onPressed: _busy
                ? null
                : () => Navigator.pushNamed(context, AppRoutes.language),
          ),
        ],
      ),
      body: SafeArea(
        child: AppPage(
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
                onPressed: _busy
                    ? null
                    : () =>
                          open(IdentityScreen(settings: settings, name: name)),
              ),
              const SizedBox(height: 22),
              AppCard(
                gradient: Theme.of(context).extension<AppGradients>()!.fresh,
                child: Text(
                  s.commonDemoInfo,
                  style: const TextStyle(color: ink),
                ),
              ),
              AppButton(
                label: s.onboardingOpenDemo,
                variant: AppButtonVariant.text,
                onPressed: _busy
                    ? null
                    : () => _save(
                        () => settings.signIn(name: name, email: ''),
                        s.authFailed,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
