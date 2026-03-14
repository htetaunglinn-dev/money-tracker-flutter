import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/providers/shared_providers.dart';

part 'settings_notifier.g.dart';

// ---------------------------------------------------------------------------
// Theme mode — persisted to SharedPreferences
// ---------------------------------------------------------------------------

const _kThemeModeKey = 'mt_theme_mode';

@Riverpod(keepAlive: true)
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() {
    final saved = ref.read(sharedPreferencesProvider).getString(_kThemeModeKey);
    return switch (saved) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  void set(ThemeMode mode) {
    final label = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      _ => 'dark',
    };
    ref.read(sharedPreferencesProvider).setString(_kThemeModeKey, label);
    state = mode;
  }
}
