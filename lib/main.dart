import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/sidequest_app.dart';
import 'settings/theme_setting.dart';
import 'storage/database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Familjen Grotesk',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final database = SideQuestDatabase();
  final themeMode = await ThemeModeNotifier.read(database);
  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        themeModeProvider.overrideWith(() => ThemeModeNotifier(themeMode)),
      ],
      child: const SideQuestApp(),
    ),
  );
}
