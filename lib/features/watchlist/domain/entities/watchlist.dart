import 'package:equatable/equatable.dart';

/// A named list of stocks the person follows.
///
/// The entity is immutable: every change returns a new watchlist, which keeps
/// BLoC state comparisons cheap and makes reordering safe.
class Watchlist extends Equatable {
  /// Creates a watchlist.
  Watchlist({
    required this.id,
    required this.name,
    required List<String> symbols,
  }) : symbols = List<String>.unmodifiable(symbols);

  /// Stable identifier used for renames, edits and deletes.
  final String id;

  /// Display name chosen by the person.
  final String name;

  /// Symbols in display order.
  final List<String> symbols;

  /// Whether [symbol] is already in this watchlist.
  bool contains(String symbol) => symbols.contains(symbol);

  /// Copy with a new [name] and/or [symbols].
  Watchlist copyWith({String? name, List<String>? symbols}) => Watchlist(
        id: id,
        name: name ?? this.name,
        symbols: symbols ?? this.symbols,
      );

  /// A copy with [symbol] appended, or this watchlist when it is already there.
  Watchlist withSymbol(String symbol) =>
      contains(symbol) ? this : copyWith(symbols: <String>[...symbols, symbol]);

  /// A copy with [symbol] removed.
  Watchlist withoutSymbol(String symbol) =>
      copyWith(symbols: symbols.where((String item) => item != symbol).toList());

  /// A copy with the symbol at [from] moved to [to].
  Watchlist withSymbolMoved({required int from, required int to}) {
    final reordered = <String>[...symbols];
    final moved = reordered.removeAt(from);
    reordered.insert(to, moved);
    return copyWith(symbols: reordered);
  }

  @override
  List<Object?> get props => <Object?>[id, name, symbols];
}
