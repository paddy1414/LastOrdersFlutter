import 'models.dart';

/// Supplies events near a point.
///
/// The Android app used Eventful, which has shut down. To bring events back,
/// implement this for a new provider and pass it to `Services` in main.dart.
abstract interface class EventsSource {
  /// Shown instead of the list when there is no provider to ask.
  bool get isAvailable;

  Future<List<Event>> near(GeoPoint point);
}

class NoEventsSource implements EventsSource {
  const NoEventsSource();

  @override
  bool get isAvailable => false;

  @override
  Future<List<Event>> near(GeoPoint point) async => const [];
}
