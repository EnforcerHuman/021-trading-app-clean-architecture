import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Third party dependencies that cannot carry injectable annotations.
@module
abstract class AppModule {
  /// Opens the shared preferences store used for local persistence.
  ///
  /// Resolved before the app starts, so every local data source receives an
  /// already loaded instance through its constructor.
  @preResolve
  Future<SharedPreferences> get sharedPreferences => SharedPreferences.getInstance();
}
