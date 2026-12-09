import 'package:hive_ce/hive.dart';
import 'package:injectable/injectable.dart';

import '../storage/app_storage.dart';

/// Third party dependencies that cannot carry injectable annotations.
@module
abstract class AppModule {
  /// Opens the Hive box every local data source writes to.
  ///
  /// Resolved before the app starts, so each data source receives an already
  /// open box through its constructor and no widget ever waits on disk.
  @preResolve
  Future<Box<dynamic>> get storageBox => AppStorage.openBox();
}
