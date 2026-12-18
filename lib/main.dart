import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
export 'app/app.dart';
export 'app/bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final b = await bootstrap();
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
