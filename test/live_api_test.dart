import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:last_orders/data/api_client.dart';

/// Runs the real client against a real server with a throwaway database:
/// `LIVE_API_URL=http://127.0.0.1:8080 flutter test test/live_api_test.dart`
void main() {
  final url = Platform.environment['LIVE_API_URL'];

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

    final bar = (await api.bars()).first;
    expect(bar.location, isNotNull);
    final rating = await api.rate(bar.id, 4);
    expect(rating.count, greaterThan(0));
    await api.postComment(bar.id, 'Lovely 🍺');
    final comment = (await api.comments(bar.id)).first;
    expect((comment.author, comment.text), ("Zoë O'Live", 'Lovely 🍺'));

    // Checks that the reply can be read; there may be no events.
    await api.events(bar.location!);

    await api.logout();
    var expired = false;
    api.onSessionExpired = () => expired = true;
    await expectLater(api.rate(bar.id, 1), throwsA(isA<ApiException>()));
    expect(expired, isTrue);
  }, skip: url == null ? 'Set LIVE_API_URL to run' : false);
}
