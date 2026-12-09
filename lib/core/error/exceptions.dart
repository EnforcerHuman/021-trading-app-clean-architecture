/// Thrown by data sources when a remote call fails.
class ServerException implements Exception {
  /// Creates the exception with a description of what went wrong.
  const ServerException(this.message);

  /// Description of the failure, safe to show to a person.
  final String message;
}

/// Thrown by data sources when locally cached data cannot be decoded.
class CacheException implements Exception {
  /// Creates the exception.
  const CacheException();
}

/// Thrown by data sources when data cannot be written to or read from disk.
class PersistenceException implements Exception {
  /// Creates the exception, keeping the underlying [cause] for logging.
  const PersistenceException(this.cause);

  /// The error that triggered this exception.
  final Object cause;
}

/// Thrown when a price is requested for a symbol the feed does not carry.
class UnknownSymbolException implements Exception {
  /// Creates the exception for [symbol].
  const UnknownSymbolException(this.symbol);

  /// The symbol that could not be found.
  final String symbol;
}
