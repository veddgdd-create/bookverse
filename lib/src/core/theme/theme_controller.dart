import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/service_locator.dart';
import '../storage/local_store.dart';

final themeControllerProvider =
    StateNotifierProvider<ThemeController, ThemeMode>((ref) {
  return ThemeController(getIt<LocalStore>());
});

class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController(this._store)
      : super(
          _store.setting('themeMode', 'system') == 'dark'
              ? ThemeMode.dark
              : _store.setting('themeMode', 'system') == 'light'
                  ? ThemeMode.light
                  : ThemeMode.system,
        );

  final LocalStore _store;

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _store.setSetting('themeMode', mode.name);
  }
}
