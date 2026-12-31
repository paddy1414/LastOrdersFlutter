import 'package:geolocator/geolocator.dart';

import 'models.dart';

/// An item with its distance from the user, when both locations are known.
class Nearby<T> {
  const Nearby(this.item, this.distanceMetres);

  Nearby.from(GeoPoint? here, this.item, GeoPoint? location)
    : distanceMetres = _distance(here, location);

  final T item;
  final double? distanceMetres;

  String get distanceLabel {
    final metres = distanceMetres;
    if (metres == null) return '';
    if (metres < 1000) return '${metres.round()} m';
    return '${(metres / 1000).toStringAsFixed(1)} km';
  }
}

/// Pairs [items] with their distance from [from]: nearest first, unknown last.
List<Nearby<T>> sortByDistance<T>(
  Iterable<T> items,
  GeoPoint? from,
  GeoPoint? Function(T) locationOf,
) {
  final result = [
    for (final item in items) Nearby.from(from, item, locationOf(item)),
  ];
  return _stableSort(
    result,
    (a, b) => (a.distanceMetres ?? double.infinity).compareTo(
      b.distanceMetres ?? double.infinity,
    ),
  );
}

/// Highest rated first, unrated last.
List<Nearby<Bar>> sortByRating(List<Nearby<Bar>> bars) => _stableSort(
  bars,
  (a, b) => (b.item.rating.average ?? 0).compareTo(a.item.rating.average ?? 0),
);

double? _distance(GeoPoint? a, GeoPoint? b) => a == null || b == null
    ? null
    : Geolocator.distanceBetween(
        a.latitude,
        a.longitude,
        b.latitude,
        b.longitude,
      );

/// `List.sort` may reorder ties; this keeps them in their original order.
List<T> _stableSort<T>(List<T> items, int Function(T, T) compare) {
  final indexed = items.indexed.toList()
    ..sort((a, b) {
      final order = compare(a.$2, b.$2);
      return order != 0 ? order : a.$1.compareTo(b.$1);
    });
  return [for (final (_, item) in indexed) item];
}
