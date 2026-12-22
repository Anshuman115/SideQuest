import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/database.dart';

/// `main` overrides this with the stored mode, so the first frame is right.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  () => ThemeModeNotifier(ThemeMode.system),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  ThemeModeNotifier(this._initial);
  final ThemeMode _initial;
  static const _key = 'theme';

  static Future<ThemeMode> read(SideQuestDatabase database) async =>
      ThemeMode.values.asNameMap()[await database.setting(_key)] ??
      ThemeMode.system;

  @override
  ThemeMode build() => _initial;

  Future<void> choose(ThemeMode mode) {
    state = mode;
    return ref.read(databaseProvider).saveSetting(_key, mode.name);
  }
}
