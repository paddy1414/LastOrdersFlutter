import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:last_orders/data/api_client.dart';
import 'package:last_orders/data/models.dart';

/// Runs the real client against a real server with a throwaway database:
/// `LIVE_API_URL=http://127.0.0.1:8080 LIVE_PHOTO=some.jpg flutter test test/live_api_test.dart`
void main() {
  final url = Platform.environment['LIVE_API_URL'];
  final photo = Platform.environment['LIVE_PHOTO'];

  test('client and server agree', () async {
    final api = ApiClient(baseUrl: url!);
    final email = 'live-${DateTime.now().microsecondsSinceEpoch}@example.com';
    final registered = await api.register(
      firstName: 'Zoë',
      lastName: "O'Live",
      email: email,
      password: 'correct horse',
    );
    expect(registered.user.firstName, 'Zoë');
    await expectLater(
      api.login(email, 'wrong'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Incorrect email or password.',
        ),
      ),
    );
    api.token = (await api.login(email, 'correct horse')).token;

    final bar = (await api.savedPlaces(PlaceKind.bar)).first;
    expect(bar.location, isNotNull);
    final rating = await api.rate(bar, 4);
    expect(rating.count, greaterThan(0));
    await api.postComment(bar, 'Lovely 🍺');
    final comment = (await api.comments(bar)).first;
    expect((comment.author, comment.text), ("Zoë O'Live", 'Lovely 🍺'));

    // Checks that the reply can be read; there may be no events.
    await api.events(bar.location!);

    // Rating a place from OpenStreetMap saves it.
    const budapest = GeoPoint(47.4979, 19.0402);
    final found = await api.places(PlaceKind.restaurant, budapest);
    expect(found.complete, isTrue);
    final place = found.places.firstWhere((p) => p.id == null);
    expect((await api.rate(place, 5)).count, 1);
    final again = await api.places(
      PlaceKind.restaurant,
      budapest,
      search: place.name,
    );
    final saved = again.places.firstWhere((p) => p.osmId == place.osmId);
    expect(saved.id, isNotNull);
    expect(saved.rating.average, 5);

    // A photo of a place shows up on it, and can be downloaded.
    final added = await api.addPhoto(place, await File(photo!).readAsBytes());
    expect(added.credit, 'Photo: Zoë');
    final withPhoto = await api.places(
      PlaceKind.restaurant,
      budapest,
      search: place.name,
    );
    expect(
      withPhoto.places.firstWhere((p) => p.osmId == place.osmId).pictureUrl,
      added.url,
    );
    final download = await http.get(Uri.parse('$url/${added.url}'));
    expect(download.headers['content-type'], 'image/jpeg');

    await api.logout();
    var expired = false;
    api.onSessionExpired = () => expired = true;
    await expectLater(api.rate(bar, 1), throwsA(isA<ApiException>()));
    expect(expired, isTrue);
  }, skip: url == null || photo == null ? 'Set LIVE_API_URL to run' : false);
}
