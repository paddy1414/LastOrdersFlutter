import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'models.dart';

/// A failure with a message that can be shown to the user.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

typedef Login = ({String token, User user});

class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _client;

  /// Sent with every request while set.
  String? token;

  /// Called when the server no longer accepts [token].
  void Function()? onSessionExpired;

  Future<Login> login(String email, String password) async =>
      _login(await _post('login.php', {'email': email, 'password': password}));

  Future<Login> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async => _login(
    await _post('register.php', {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'password': password,
    }),
  );

  Future<void> logout() => _post('logout.php', const {});

  Future<List<Bar>> bars() async =>
      _list(await _send('GET', 'bars.php'), 'bars', Bar.fromJson);

  Future<List<Comment>> comments(int barId) async => _list(
    await _send('GET', 'comments.php?barId=$barId'),
    'comments',
    Comment.fromJson,
  );

  /// Adds the user's comment, replacing any they already left on this bar.
  Future<void> postComment(int barId, String text) =>
      _post('comments.php?barId=$barId', {'text': text});

  /// Sets the user's rating and returns the bar's new average.
  Future<Rating> rate(int barId, int stars) async => Rating.fromJson(
    await _post('ratings.php?barId=$barId', {'stars': stars}),
  );

  /// Upcoming events near [point], soonest first.
  Future<List<Event>> events(GeoPoint point) async => _list(
    await _send(
      'GET',
      'events?latitude=${point.latitude}&longitude=${point.longitude}',
    ),
    'events',
    Event.fromJson,
  );

  /// Pubs and bars on OpenStreetMap that aren't in the app yet. Admins only.
  Future<List<OsmPlace>> osmPlaces(GeoPoint point, int kilometres) async =>
      _list(
        await _send(
          'GET',
          'osm/bars?latitude=${point.latitude}&longitude=${point.longitude}'
              '&kilometres=$kilometres',
          // The server waits up to 35 seconds for OpenStreetMap.
          timeout: const Duration(seconds: 40),
        ),
        'places',
        OsmPlace.fromJson,
      );

  /// Adds places by their id and returns how many were new. Admins only.
  Future<int> addOsmPlaces(List<String> ids) async =>
      (await _post('osm/bars', {'ids': ids}))['added'] as int;

  Login _login(Map<String, dynamic> json) => (
    token: json['token'] as String,
    user: User.fromJson(json['user'] as Map<String, dynamic>),
  );

  List<T> _list<T>(
    Map<String, dynamic> json,
    String key,
    T Function(Map<String, dynamic>) parse,
  ) => [
    for (final item in json[key] as List) parse(item as Map<String, dynamic>),
  ];

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Duration? timeout,
  }) async {
    final limit = timeout ?? this.timeout;
    final sentToken = token;
    final request = http.Request(method, Uri.parse('$baseUrl/$path'));
    if (sentToken != null) {
      request.headers['Authorization'] = 'Bearer $sentToken';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(limit);
    } on TimeoutException {
      _log('$method $path -> no reply within ${limit.inSeconds}s');
      throw const ApiException('The server took too long to respond.');
    } on Exception catch (e) {
      _log('$method $path -> $e');
      throw const ApiException("Can't reach the server.");
    }

    final text = utf8.decode(response.bodyBytes, allowMalformed: true);
    _log('$method $path -> ${response.statusCode}\n$text');

    Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      json = null;
    }
    if (response.statusCode == 200 && json is Map<String, dynamic>) return json;

    // Ignore a late 401 for a token that has since been replaced.
    if (response.statusCode == 401 && sentToken != null && sentToken == token) {
      onSessionExpired?.call();
    }
    final message = json is Map ? json['error'] : null;
    throw ApiException(
      message is String ? message : 'The server sent an unexpected response.',
    );
  }

  /// Prints to the `flutter run` console, in debug builds only. Leaves out the
  /// login token, as anyone holding it could use the account.
  void _log(String message) {
    if (!kDebugMode) return;
    final safe = message.replaceAll(
      RegExp(r'"token"\s*:\s*"[^"]*"'),
      '"token":"(hidden)"',
    );
    // Android cuts off long lines.
    for (final part in RegExp(r'.{1,800}', unicode: true).allMatches(safe)) {
      debugPrint('[api] ${part[0]}');
    }
  }
}
