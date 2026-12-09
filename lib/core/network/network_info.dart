import 'package:injectable/injectable.dart';

/// Tells the data layer whether a remote call can be attempted.
abstract class NetworkInfo {
  /// Whether the device currently has a usable connection.
  Future<bool> get isConnected;
}

/// The market feed in this app is generated in memory, so the device is always
/// online. Repositories still ask this question and still map a negative answer
/// to a `NetworkFailure`, so swapping in a real connectivity check (for example
/// `connectivity_plus`) when a backend is added needs no other change.
@LazySingleton(as: NetworkInfo)
class AlwaysOnlineNetworkInfo implements NetworkInfo {
  /// Creates the check.
  const AlwaysOnlineNetworkInfo();

  @override
  Future<bool> get isConnected async => true;
}
