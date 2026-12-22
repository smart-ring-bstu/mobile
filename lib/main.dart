import 'package:flutter/material.dart';
import 'core/data/deepseek_analysis_gateway.dart';
import 'app/app.dart';
import 'app/bootstrap.dart';
export 'app/app.dart';
export 'app/bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const apiKey = String.fromEnvironment('DEEPSEEK_API_KEY');

  final b = await bootstrap(
    analysis: DeepSeekAnalysisGateway(apiKey: apiKey),
  );
  runApp(
    SmartRingApp(
      settings: b.settings,
      family: b.family,
      repository: b.repository,
      simulator: b.simulator,
      onClosed: b.onClosed,
      storageError: b.storageError,
    ),
  );
}
