import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:last_orders/data/api_client.dart';
import 'package:last_orders/data/models.dart';

import 'fakes.dart';

void main() {
  late List<String> lines;
  final original = debugPrint;
  setUp(() {
    lines = [];
    debugPrint = (message, {wrapWidth}) => lines.add(message!);
  });
  tearDown(() => debugPrint = original);

  ApiClient client(Future<http.Response> Function(http.Request) server) =>
      ApiClient(baseUrl: 'http://test', client: MockClient(server));

  test('prints the whole reply, in pieces Android will not cut', () async {
    final title = 'é🍺' * 700;
    final body = {
      'events': [eventJson(title, '2027-01-07T20:00')],
    };
    await client((_) async => reply(body)).events(const GeoPoint(53, -6));
    expect(lines.first, '[api] GET events?latitude=53.0&longitude=-6.0 -> 200');
    expect(lines.length, greaterThan(2));
    expect(lines.skip(1).map((l) => l.substring(6)).join(), reply(body).body);
  });

  test('hides the password and login token', () async {
    final login = await client(
      (_) async => reply({'token': 'secret-token', 'user': userJson}),
    ).login('anna@example.com', 'secret-pass');
    expect(login.token, 'secret-token');
    expect(lines.join(), contains('(hidden)'));
    expect(lines.join(), isNot(contains('secret')));
  });

  test('prints errors', () async {
    final api = client(
      (_) async => http.Response('<html>Bad gateway</html>', 502),
    );
    await expectLater(
      api.savedPlaces(PlaceKind.bar),
      throwsA(isA<ApiException>()),
    );
    expect(lines, [
      '[api] GET bars.php?kind=bar -> 502',
      '[api] <html>Bad gateway</html>',
    ]);
    lines.clear();
    final down = client((_) => throw http.ClientException('down'));
    await expectLater(
      down.savedPlaces(PlaceKind.bar),
      throwsA(isA<ApiException>()),
    );
    expect(lines.single, contains('down'));
  });
}
