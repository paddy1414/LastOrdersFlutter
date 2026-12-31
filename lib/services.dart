import 'package:flutter/widgets.dart';

import 'data/api_client.dart';
import 'data/events_source.dart';
import 'data/location_service.dart';
import 'data/session.dart';

/// Makes the app's services available to every screen.
class Services extends InheritedWidget {
  const Services({
    super.key,
    required this.api,
    required this.session,
    this.location = const LocationService(),
    this.events = const NoEventsSource(),
    required super.child,
  });

  final ApiClient api;
  final Session session;
  final LocationService location;
  final EventsSource events;

  /// Safe to call from `initState`; services never change while running.
  static Services of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<Services>()!;

  @override
  bool updateShouldNotify(Services oldWidget) => false;
}
