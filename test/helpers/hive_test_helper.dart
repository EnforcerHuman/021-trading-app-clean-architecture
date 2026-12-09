import 'dart:io';

import 'package:hive_ce/hive.dart';
import 'package:trading_app/core/storage/app_storage.dart';

Directory? _directory;
bool _initialised = false;

/// Opens a real Hive box in a temporary directory and empties it.
///
/// The tests use the real box rather than a fake so the storage layer is
/// exercised the way the app uses it, including Hive's own value conversion.
Future<Box<dynamic>> openTestBox() async {
  if (!_initialised) {
    _directory = await Directory.systemTemp.createTemp('trading_app_hive_test');
    Hive.init(_directory!.path);
    _initialised = true;
  }
  final box = await AppStorage.openBox();
  await box.clear();
  return box;
}

/// Closes Hive and removes the temporary directory.
Future<void> closeTestHive() async {
  await Hive.close();
  final directory = _directory;
  _directory = null;
  _initialised = false;
  if (directory == null) return;
  try {
    await directory.delete(recursive: true);
  } on FileSystemException {
    // The temporary directory is disposable; a failed delete is not a failure.
  }
}
