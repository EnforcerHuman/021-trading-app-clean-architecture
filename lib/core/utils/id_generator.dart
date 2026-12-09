import 'package:injectable/injectable.dart';

/// Produces identifiers for orders and watchlists.
abstract class IdGenerator {
  /// The next unique identifier.
  String next();
}

/// [IdGenerator] built from the microsecond clock plus a counter, which keeps
/// ids unique inside a session and ordered by creation time.
@LazySingleton(as: IdGenerator)
class TimestampIdGenerator implements IdGenerator {
  int _sequence = 0;

  @override
  String next() => '${DateTime.now().microsecondsSinceEpoch}_${_sequence++}';
}
