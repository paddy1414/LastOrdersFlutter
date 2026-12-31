import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'models.dart';

class LocationService {
  const LocationService();

  /// The user's position, or null if it is off, refused or unavailable.
  Future<GeoPoint?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }
      final position =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 10),
            ),
          );
      return GeoPoint(position.latitude, position.longitude);
    } catch (error) {
      debugPrint('Location unavailable: $error');
      return null;
    }
  }
}
