import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ai/ai_configuration.dart';
import 'app/sidequest_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final configuration = await const AiSettingsStore().read();
  runApp(
    ProviderScope(
      overrides: [
        aiConfigurationProvider.overrideWith(
          () => AiConfigurationNotifier(configuration),
        ),
      ],
      child: const SideQuestApp(),
    ),
  );
}
