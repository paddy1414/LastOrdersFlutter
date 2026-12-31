import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:last_orders/data/api_client.dart';
import 'package:last_orders/data/location_service.dart';
import 'package:last_orders/data/models.dart';
import 'package:last_orders/data/photo_picker.dart';
import 'package:last_orders/data/session.dart';
import 'package:last_orders/main.dart';
import 'package:last_orders/services.dart';

class MemoryStore implements SessionStore {
  MemoryStore([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String value) async => this.value = value;
  @override
  Future<void> clear() async => value = null;
}

class FakePhotos implements PhotoPicker {
  bool? camera;

  @override
  Future<Uint8List?> pick({required bool camera}) async {
    this.camera = camera;
    return Uint8List.fromList([1, 2, 3]);
  }
}

class FakeLocation implements LocationService {
  const FakeLocation(this.point);

  final GeoPoint? point;

  @override
  Future<GeoPoint?> current() async => point;
}

const dublin = GeoPoint(53.3498, -6.2603);

const userJson = {
  'id': 7,
  'firstName': 'Anna',
  'lastName': 'Byrne',
  'email': 'anna@example.com',
};

final savedSession = jsonEncode({'token': 'saved-token', 'user': userJson});

Map<String, dynamic> barJson(
  int id,
  String name, {
  double? latitude,
  double? longitude,
  double? average,
}) => {
  'id': id,
  'name': name,
  'address': '',
  'latitude': latitude,
  'longitude': longitude,
  'phone': '',
  'openingHours': '',
  'wheelchairAccessible': false,
  'pictureUrl': '',
  'webUrl': '',
  'averageRating': average,
  'ratingCount': average == null ? 0 : 1,
};

Map<String, dynamic> eventJson(
  String title,
  String start, {
  bool hasTime = true,
  String venue = '',
  String credit = '',
}) => {
  'title': title,
  'start': start,
  'hasTime': hasTime,
  'venue': venue,
  'credit': credit,
  'address': '',
  'description': '',
  'pictureUrl': '',
  'webUrl': '',
  'latitude': null,
  'longitude': null,
};

http.Response reply(Object body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

/// Starts the whole app against a fake server.
Future<void> pumpApp(
  WidgetTester tester,
  Future<http.Response> Function(http.Request) server, {
  MemoryStore? store,
  GeoPoint? location = dublin,
  PhotoPicker photos = const PhotoPicker(),
}) async {
  final api = ApiClient(baseUrl: 'http://test', client: MockClient(server));
  final session = Session(api, store ?? MemoryStore());
  await tester.pumpWidget(
    Services(
      api: api,
      session: session,
      location: FakeLocation(location),
      photos: photos,
      child: LastOrdersApp(session: session),
    ),
  );
  await session.restore();
  await tester.pumpAndSettle();
}
