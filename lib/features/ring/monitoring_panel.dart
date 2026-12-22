import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../../core/data/monitoring_gateway.dart';
import '../../core/models/monitoring_profile.dart';
import '../../core/widgets/components.dart';
import '../../l10n/generated/app_strings.dart';
import '../family/family_controller.dart';

Future<void> _edit(
  BuildContext context,
  FamilyController family,
  String id, {
  required bool binding,
}) async {
  final s = AppStrings.of(context), profile = family.profileFor(id);
  var first = binding
      ? family.bindingFor(id)?.ringId ?? ''
      : profile.conditions;
  var second = binding ? profile.phoneId : profile.details;
  String? error;
  await showDialog<void>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (context, refresh) => AlertDialog(
        title: Text(binding ? s.bindRing : s.healthData),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(binding ? s.bindingNote : s.healthNote),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: first,
                onChanged: (v) => first = v,
                decoration: InputDecoration(
                  labelText: binding ? s.ringId : s.conditions,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: second,
                onChanged: (v) => second = v,
                maxLines: binding ? 1 : 3,
                decoration: InputDecoration(
                  labelText: binding ? s.phoneId : s.conditionDetails,
                ),
              ),
              if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(s.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              if (binding) {
                final result = family.bindRing(
                  id,
                  ringId: first,
                  phoneId: second,
                );
                if (result != BindingResult.bound) {
                  refresh(
                    () => error = result == BindingResult.conflict
                        ? s.bindingConflict
                        : s.bindingInvalid,
                  );
                  return;
                }
              } else {
                family.updateConditions(id, first, second);
              }
              Navigator.pop(dialog);
            },
            child: Text(s.save),
          ),
        ],
      ),
    ),
  );
}

class BindingPanel extends StatelessWidget {
  const BindingPanel({super.key, required this.family, required this.id});
  final FamilyController family;
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context), binding = family.bindingFor(id);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (binding != null) ...[
            Text('${s.ringId} · ${binding.ringId}'),
            Text('${s.phoneId} · ${binding.phoneId}'),
          ],
          AppButton(
            label: s.bindRing,
            variant: AppButtonVariant.outlined,
            onPressed: () => _edit(context, family, id, binding: true),
          ),
          if (binding != null)
            TextButton(
              onPressed:
                  family.canExchange(id) &&
                      family.canMeasure(id) &&
                      !family.fetching(id)
                  ? () async {
                      final ok = await family.fetchPhoneReading(id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(ok ? s.phoneReceived : s.phoneFailed),
                          ),
                        );
                      }
                    }
                  : null,
              child: Text(s.fromPhone),
            ),
          if (!family.canExchange(id)) Text(s.deliveryOffline),
        ],
      ),
    );
  }
}

class MonitoringPanel extends StatelessWidget {
  const MonitoringPanel({
    super.key,
    required this.family,
    required this.id,
    this.controls = false,
  });
  final FamilyController family;
  final String id;
  final bool controls;
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context),
        range = family.baselineFor(id),
        alert = family.alertFor(id),
        profile = family.profileFor(id);
    final nf = NumberFormat('0.##', s.localeName);
    final allowed =
        family.canMeasure(id) &&
        (family.memberById(id).ring?.batteryLevel ?? 0) >= 6 &&
        range != null;
  Widget response(bool report) {
  final result = family.resultFor(id, report: report);

  final message = switch (result.state) {
    Delivery.idle => '',
    Delivery.offline => s.deliveryOffline,
    Delivery.sending => s.deliveryPending,
    Delivery.demo => s.demoDelivery,
    Delivery.received => result.text!,
    Delivery.failed => s.deliveryError,
  };

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (message.isNotEmpty)
        if (result.state == Delivery.received)
          MarkdownBody(
            data: message,
            selectable: true,
            styleSheet: MarkdownStyleSheet.fromTheme(
              Theme.of(context),
            ).copyWith(
              p: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                  ),
              h1: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              h2: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              h3: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              blockquotePadding: const EdgeInsets.all(12),
            ),
          )
        else
          Text(message),

      if (!report && result.state == Delivery.failed)
        TextButton(
          onPressed: () => family.sendAlert(id),
          child: Text(s.commonRetry),
        ),
    ],
  );
}

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (controls)
          AppCard(
            child: Column(
              children: [
                AppSectionTitle(title: s.demoScenarios),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.internetToggle),
                  value: family.hasInternet(id),
                  onChanged: (v) => family.setInternet(id, v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.wearToggle),
                  value: family.isWorn(id),
                  onChanged: (v) => family.setWorn(id, v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.signalToggle),
                  value: family.hasSignal(id),
                  onChanged: (v) => family.setSignal(id, v),
                ),
                Text(s.repeatNote),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final high in [true, false])
                      OutlinedButton(
                        onPressed: allowed
                            ? () => family.simulateDeviation(id, high: high)
                            : null,
                        child: Text(high ? s.simulateHigh : s.simulateLow),
                      ),
                  ],
                ),
              ],
            ),
          ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.baselineLabel,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (range == null)
                Text(s.waitWeek)
              else ...[
                Text(
                  '${nf.format(range.low)}–${nf.format(range.high)} ${s.unit}',
                ),
                Text('${s.medianPulse} · ${nf.format(range.median)} ${s.unit}'),
              ],
              Text('${s.alertCount} · ${profile.notifications}'),
              TextButton(
                onPressed: () => _edit(context, family, id, binding: false),
                child: Text(s.healthData),
              ),
              if (alert != null) ...[
                const Divider(),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    alert.high ? s.aboveRange : s.belowRange,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '${s.startPulse} · ${s.homeHeartRateValue(alert.initial.bpm)}',
                ),
                Text(
                  '${s.deviation} · ${nf.format(alert.deviation)} ${s.unit}',
                ),
                Text('${s.repeatProgress} · ${alert.repeats.length}/5'),
                for (final row in alert.repeats)
                  Text(
                    '${DateFormat.Hms(s.localeName).format(row.measuredAt.toLocal())} · ${s.homeHeartRateValue(row.bpm)}',
                  ),
                response(false),
              ],
              if (!controls && range != null) ...[
                AppButton(
                  label: s.requestReport,
                  onPressed:
                      family.resultFor(id, report: true).state ==
                          Delivery.sending
                      ? null
                      : () => family.requestReport(id),
                ),
                response(true),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
