import 'package:injectable/injectable.dart';

/// Supplies the current time so time dependent domain logic stays testable.
abstract class Clock {
  /// The current instant.
  DateTime now();
}

/// [Clock] backed by the system clock.
@LazySingleton(as: Clock)
class SystemClock implements Clock {
  /// Creates the clock.
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
