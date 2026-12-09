import '../../domain/entities/watchlist.dart';

/// Data layer representation of a [Watchlist].
///
/// This is the only class that knows how a watchlist is shaped on disk.
class WatchlistModel {
  /// Creates a model.
  const WatchlistModel({
    required this.id,
    required this.name,
    required this.symbols,
  });

  /// Builds a model from a domain [Watchlist].
  factory WatchlistModel.fromEntity(Watchlist entity) => WatchlistModel(
        id: entity.id,
        name: entity.name,
        symbols: entity.symbols,
      );

  /// Reads a model from its stored JSON form.
  factory WatchlistModel.fromJson(Map<String, dynamic> json) => WatchlistModel(
        id: json['id'] as String,
        name: json['name'] as String,
        symbols: (json['symbols'] as List<dynamic>).cast<String>(),
      );

  /// Stable identifier.
  final String id;

  /// Display name.
  final String name;

  /// Symbols in display order.
  final List<String> symbols;

  /// The JSON form written to disk.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'symbols': symbols,
      };

  /// Converts to the domain entity.
  Watchlist toEntity() => Watchlist(id: id, name: name, symbols: symbols);
}
