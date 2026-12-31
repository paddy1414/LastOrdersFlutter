import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:last_orders/widgets/bar_cover.dart';

import 'fakes.dart';

void main() {
  final bars = [
    {
      ...barJson(1, 'Far', latitude: 53.27, longitude: -9.05, average: 4.5),
      'pictureUrl': 'https://example.com/far.jpg',
    },
    barJson(2, 'Near', latitude: 53.34, longitude: -6.26, average: 2),
  ];
  Future<http.Response> server(http.Request request) async =>
      switch (request.url.path) {
        '/login.php' => reply({'token': 'new-token', 'user': userJson}),
        '/logout.php' => reply({'ok': true}),
        '/bars.php' => reply({'bars': bars}),
        '/places' => reply({'places': bars, 'complete': true}),
        '/ratings.php' => reply({'averageRating': 3.5, 'ratingCount': 2}),
        '/comments.php' => reply({'comments': <Object>[]}),
        _ => reply({'error': 'no such page'}, 404),
      };

  testWidgets('logs in, saves the session and logs out', (tester) async {
    final store = MemoryStore();
    final requests = <http.Request>[];
    await pumpApp(tester, (request) {
      requests.add(request);
      return server(request);
    }, store: store);

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsNWidgets(2));
    expect(requests, isEmpty);

    await tester.enterText(find.byKey(const Key('email')), 'anna@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'secret-pass');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Bars around you'), findsOneWidget);
    expect(store.value, contains('new-token'));
    expect(store.value, isNot(contains('secret-pass')));

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);
    expect(store.value, isNull);
    expect(requests.last.headers['Authorization'], 'Bearer new-token');
  });

  testWidgets('shows why a login failed', (tester) async {
    await pumpApp(
      tester,
      (_) async => reply({'error': 'Incorrect email or password.'}, 401),
    );
    await tester.enterText(find.byKey(const Key('email')), 'a@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'wrong');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });

  testWidgets('registering asks for names and a longer password', (
    tester,
  ) async {
    await pumpApp(tester, server);
    expect(find.byKey(const Key('firstName')), findsNothing);
    await tester.tap(find.text('Register a new account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('password')), 'short');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 8 characters'), findsOneWidget);
    expect(find.text('This field is required'), findsNWidgets(3));
  });

  testWidgets('lists bars by distance, then by rating', (tester) async {
    await pumpApp(tester, server, store: MemoryStore(savedSession));
    await tester.tap(find.text('Bars around you'));
    await tester.pumpAndSettle();
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Near'), lessThan(top('Far')));
    final screen = tester.getSize(find.byType(Scaffold).last).width;
    // With a photo or without, they are the same size.
    expect(find.byType(BarCover), findsNWidgets(2));
    for (final cover in find.byType(BarCover).evaluate()) {
      expect(cover.size, Size(screen - 32, 200));
    }

    await tester.tap(find.text('Distance'));
    await tester.pumpAndSettle();
    expect(top('Far'), lessThan(top('Near')));
  });

  testWidgets('still lists bars without a location', (tester) async {
    await pumpApp(
      tester,
      server,
      store: MemoryStore(savedSession),
      location: null,
    );
    await tester.tap(find.text('Bars around you'));
    await tester.pumpAndSettle();
    expect(find.text('Near'), findsOneWidget);
    expect(
      find.text('Turn on location to see everything near you.'),
      findsOneWidget,
    );
  });

  testWidgets('recovers from a server failure on retry', (tester) async {
    var down = true;
    await pumpApp(
      tester,
      (request) => down ? throw http.ClientException('down') : server(request),
      store: MemoryStore(savedSession),
    );
    await tester.tap(find.text('Bars around you'));
    await tester.pumpAndSettle();
    expect(find.text("Can't reach the server."), findsOneWidget);
    down = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Near'), findsOneWidget);
  });

  testWidgets('rates a bar and shows the new average', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    http.Request? rating;
    await pumpApp(tester, (request) {
      if (request.url.path == '/ratings.php') rating = request;
      return server(request);
    }, store: MemoryStore(savedSession));
    await tester.tap(find.text('Bars around you'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Near'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('5 stars'));
    await tester.pumpAndSettle();
    expect(rating!.url.query, 'barId=2');
    expect(jsonDecode(rating!.body), {'stars': 5});
    expect(rating!.headers['Authorization'], 'Bearer saved-token');
    expect(find.text('3.5 (2)'), findsOneWidget);
  });

  testWidgets('a bar without comments shows an empty state, and posts', (
    tester,
  ) async {
    final posted = <Object?>[];
    await pumpApp(tester, (request) {
      if (request.method == 'POST') posted.add(jsonDecode(request.body));
      return server(request);
    }, store: MemoryStore(savedSession));
    await tester.tap(find.text('Bars around you'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Near'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comments'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No comments yet'), findsOneWidget);
    await tester.tap(find.byTooltip('Post comment'));
    await tester.pumpAndSettle();
    expect(posted, isEmpty);
    await tester.enterText(find.byType(TextField), ' Great stout ');
    await tester.tap(find.byTooltip('Post comment'));
    await tester.pumpAndSettle();
    expect(posted, [
      {'text': 'Great stout'},
    ]);
  });

  testWidgets('an expired session returns to login from any screen', (
    tester,
  ) async {
    final store = MemoryStore(savedSession);
    await pumpApp(
      tester,
      (request) async => request.method == 'POST'
          ? reply({'error': 'Your session has expired.'}, 401)
          : server(request),
      store: store,
    );
    await tester.tap(find.text('Bars around you'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Near'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comments'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Hello');
    await tester.tap(find.byTooltip('Post comment'));
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);
    expect(store.value, isNull);
  });

  testWidgets('a corrupt saved session falls back to login', (tester) async {
    await pumpApp(tester, server, store: MemoryStore('{not json'));
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('lists events near the user and shows one', (tester) async {
    final requests = <http.Request>[];
    await pumpApp(tester, (request) async {
      requests.add(request);
      return reply({
        'events': [
          eventJson(
            'Pub quiz',
            '2027-01-02T20:00',
            venue: 'Near',
            credit: 'Fáilte Ireland',
          ),
          eventJson('Festival', '2027-02-03T00:00', hasTime: false),
        ],
      });
    }, store: MemoryStore(savedSession));
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(requests.single.url.path, '/events');
    expect(requests.single.url.queryParameters, {
      'latitude': '53.3498',
      'longitude': '-6.2603',
    });
    expect(requests.single.headers['Authorization'], 'Bearer saved-token');
    expect(find.text('Sat, Jan 2, 8:00 PM'), findsOneWidget);
    expect(find.text('Wed, Feb 3'), findsOneWidget);

    await tester.tap(find.text('Pub quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Near'), findsOneWidget);
    expect(find.text('Listing from Fáilte Ireland'), findsOneWidget);
    expect(find.text('Tickets and details'), findsNothing);
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('No map location is available.'), findsOneWidget);
  });

  testWidgets('events need a location', (tester) async {
    await pumpApp(
      tester,
      server,
      store: MemoryStore(savedSession),
      location: null,
    );
    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(
      find.text('Turn on location to find events near you.'),
      findsOneWidget,
    );
  });

  testWidgets('searches restaurants and rates an unsaved one', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    final requests = <http.Request>[];
    await pumpApp(tester, (request) async {
      requests.add(request);
      if (request.url.path != '/places') return server(request);
      final place = barJson(
        0,
        'Kis Étterem',
        latitude: 53.35,
        longitude: -6.26,
      );
      return reply({
        'places': [
          if (request.url.queryParameters['search'] != 'zzz')
            {...place, 'id': null, 'osmId': 'node/7', 'kind': 'restaurant'},
        ],
        'complete': false,
      });
    }, store: MemoryStore(savedSession));
    await tester.tap(find.text('Restaurants'));
    await tester.pumpAndSettle();
    expect(requests.last.url.queryParameters['kind'], 'restaurant');
    expect(find.textContaining("Can't reach OpenStreetMap"), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search')), 'zzz');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('No restaurants found.'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kis Étterem'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('4 stars'));
    await tester.pumpAndSettle();
    final rating = requests.lastWhere((r) => r.url.path == '/ratings.php');
    expect(rating.url.queryParameters, {'osmId': 'node/7'});
    expect(find.text('3.5 (2)'), findsOneWidget);
  });

  testWidgets('shows a place and the user on a map', (tester) async {
    await pumpApp(tester, server, store: MemoryStore(savedSession));
    await tester.tap(find.text('Bars around you'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Near'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('The place'), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    // This server has none.
    expect(find.text('Satellite view'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('adds a photo of a place', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    http.Request? upload;
    final photos = FakePhotos();
    await pumpApp(
      tester,
      (request) async {
        if (request.url.path != '/photos') return server(request);
        upload = request;
        return reply({
          'pictureUrl': 'photos/9.jpg',
          'pictureCredit': 'Photo: Anna',
        });
      },
      store: MemoryStore(savedSession),
      photos: photos,
    );
    await tester.tap(find.text('Bars around you'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Near'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();
    expect(photos.camera, isTrue);
    expect(upload!.url.query, 'barId=2');
    expect(upload!.bodyBytes, [1, 2, 3]);
    expect(upload!.headers['Authorization'], 'Bearer saved-token');
    expect(find.text('Photo: Anna'), findsOneWidget);
    expect(
      tester
          .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
          .imageUrl,
      'http://test/photos/9.jpg',
    );
  });

  testWidgets('switches to satellite and back', (tester) async {
    await pumpApp(
      tester,
      (request) async => request.url.path == '/satellite'
          ? reply({'available': true})
          : server(request),
      store: MemoryStore(savedSession),
    );
    await tester.tap(find.text('Bars around you'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Near'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Satellite view'));
    await tester.pumpAndSettle();
    final layer = tester.widget<TileLayer>(find.byType(TileLayer));
    expect(layer.urlTemplate, 'http://test/satellite/{z}/{y}/{x}');
    expect(layer.tileProvider.headers['Authorization'], 'Bearer saved-token');
    expect(find.textContaining('Powered by Esri'), findsOneWidget);
    expect(find.bySemanticsLabel('The place'), findsOneWidget);

    await tester.tap(find.text('Map view'));
    await tester.pumpAndSettle();
    final streets = tester.widget<TileLayer>(find.byType(TileLayer));
    expect(streets.urlTemplate, contains('openstreetmap.org'));
    // Only our own server gets the login token.
    expect(streets.tileProvider.headers, isNot(contains('Authorization')));
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
  });
}
