import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

import '../storage/app_storage.dart';

/// Owns the app's brightness choice.
///
/// The choice is one of light, dark or follow the system, and it is saved in the
/// same Hive box the rest of the app's state lives in, so it survives a restart.
/// Following the system is the default for anyone who has never chosen.
class ThemeCubit extends Cubit<ThemeMode> {
  /// Creates the cubit, reading the saved choice from [box].
  ThemeCubit(this._box) : super(_read(_box));

  final Box<dynamic> _box;

  static ThemeMode _read(Box<dynamic> box) {
    final stored = box.get(AppStorage.themeModeKey);
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  /// Switches brightness and saves the choice.
  Future<void> setMode(ThemeMode mode) async {
    emit(mode);
    await _box.put(AppStorage.themeModeKey, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
  }
}
