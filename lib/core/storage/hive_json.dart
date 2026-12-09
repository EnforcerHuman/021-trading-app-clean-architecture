/// Helpers that turn values Hive hands back into the shapes the models expect.
///
/// Hive stores nested maps as `Map<dynamic, dynamic>` and lists as
/// `List<dynamic>`, while every model's `fromJson` takes `Map<String, dynamic>`.
/// Converting in one place keeps that detail out of the data sources.
library;

/// Returns [value] as a `Map<String, dynamic>`, converting nested values too.
///
/// Throws [FormatException] when [value] is not a map, which the data sources
/// turn into a cache failure.
Map<String, dynamic> asStringKeyedMap(Object? value) {
  if (value is! Map) throw const FormatException('expected a map');
  return value.map(
    (Object? key, Object? item) => MapEntry<String, dynamic>(key.toString(), asJsonValue(item)),
  );
}

/// Returns [value] with every nested map and list converted, or unchanged.
Object? asJsonValue(Object? value) {
  if (value is Map) return asStringKeyedMap(value);
  if (value is List) return value.map(asJsonValue).toList(growable: false);
  return value;
}
