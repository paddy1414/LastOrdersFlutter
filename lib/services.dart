import 'package:flutter/widgets.dart';

import 'data/api_client.dart';
import 'data/location_service.dart';
import 'data/photo_picker.dart';
import 'data/session.dart';

/// Makes the app's services available to every screen.
class Services extends InheritedWidget {
  const Services({
    super.key,
    required this.api,
    required this.session,
    this.location = const LocationService(),
    this.photos = const PhotoPicker(),
    required super.child,
  });

  final ApiClient api;
  final Session session;
  final LocationService location;
  final PhotoPicker photos;

  /// Safe to call from `initState`; services never change while running.
  static Services of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<Services>()!;

  @override
  bool updateShouldNotify(Services oldWidget) => false;
}
