import 'package:flutter/material.dart';

import '../../app/app_settings_controller.dart';
import '../../core/widgets/components.dart';
import '../../l10n/generated/app_strings.dart';

class IdentityScreen extends StatefulWidget {
  const IdentityScreen({super.key, required this.settings, required this.name});
  final AppSettingsController settings;
  final String name;

  @override
  State<IdentityScreen> createState() => _IdentityScreenState();
}

class _IdentityScreenState extends State<IdentityScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit({bool demo = false}) async {
    if (_saving || (!demo && !_form.currentState!.validate())) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await widget.settings.signIn(
        name: widget.name,
        email: demo ? '' : _email.text.trim(),
      );
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.of(context).authFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.authTitle)),
      body: SafeArea(
        child: AppPage(
          child: SingleChildScrollView(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(s.commonDemoInfo),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: _email,
                    enabled: !_saving,
                    autocorrect: false,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: s.onboardingEmail,
                      errorMaxLines: 4,
                    ),
                    validator: (value) =>
                        RegExp(r'^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$')
                            .hasMatch(value?.trim() ?? '')
                        ? null
                        : s.onboardingInvalidEmail,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    enabled: !_saving,
                    obscureText: true,
                    enableSuggestions: false,
                    autocorrect: false,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: s.onboardingPin,
                      errorMaxLines: 4,
                    ),
                    validator: (value) =>
                        value == '0000' ? null : s.onboardingRequired,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 12),
                  Text(s.onboardingDemoPin),
                  const SizedBox(height: 22),
                  AppButton(
                    label: s.onboardingSignIn,
                    onPressed: _saving ? null : () => _submit(),
                  ),
                  AppButton(
                    label: s.onboardingOpenDemo,
                    variant: AppButtonVariant.text,
                    onPressed: _saving ? null : () => _submit(demo: true),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
