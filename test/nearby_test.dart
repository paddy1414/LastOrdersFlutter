import 'package:flutter_test/flutter_test.dart';
import 'package:last_orders/data/models.dart';
import 'package:last_orders/data/nearby.dart';
import 'package:last_orders/screens/web_screen.dart';

import 'fakes.dart';

void main() {
  const near = Bar(
    id: 1,
    name: 'Near',
    location: GeoPoint(53.3451, -6.2672),
    rating: Rating(3, 1),
  );
  const far = Bar(
    id: 2,
    name: 'Far',
    location: GeoPoint(53.2719, -9.0535),
    rating: Rating(4.5, 2),
  );
  const unknown = Bar(id: 3, name: 'Unknown');

  List<String> names(List<Nearby<Bar>> bars) => [
    for (final bar in bars) bar.item.name,
  ];

  test('nearest first, unknown distance last', () {
    final sorted = sortByDistance(
      [unknown, far, near],
      dublin,
      (bar) => bar.location,
    );
    expect(names(sorted), ['Near', 'Far', 'Unknown']);
    expect(sorted[0].distanceMetres, closeTo(690, 30));
    expect(sorted[0].distanceLabel, endsWith(' m'));
    expect(sorted[1].distanceMetres, closeTo(186000, 2000));
    expect(sorted[1].distanceLabel, endsWith(' km'));
    expect(sorted[2].distanceLabel, '');
  });

  test('keeps the server order without a location', () {
    final sorted = sortByDistance(
      [unknown, far, near],
      null,
      (bar) => bar.location,
    );
    expect(names(sorted), ['Unknown', 'Far', 'Near']);
  });

  test('highest rated first, unrated last', () {
    final sorted = sortByRating(
      sortByDistance([unknown, near, far], dublin, (bar) => bar.location),
    );
    expect(names(sorted), ['Far', 'Near', 'Unknown']);
  });

  test('only https web pages are opened', () {
    expect(webAddress('https://example.com/a')?.host, 'example.com');
    for (final bad in ['', 'javascript:alert(1)', 'file:///x', 'a bar']) {
      expect(webAddress(bad), isNull, reason: bad);
    }
  });
}
