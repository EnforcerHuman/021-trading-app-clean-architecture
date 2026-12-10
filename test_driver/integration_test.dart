// Driver for the device flows: writes each screenshot the test takes to
// artifacts/screens on the host, which the workflow publishes as evidence.
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  await integrationDriver(
    onScreenshot: (String name, List<int> bytes, [Map<String, Object?>? args]) async {
      final file = File('artifacts/screens/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes);
      print('SHOT $name -> ${file.path}');
      return true;
    },
  );
}
