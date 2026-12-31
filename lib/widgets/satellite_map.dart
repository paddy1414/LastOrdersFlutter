import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';

/// Whether this build has a Google Maps key. Only looked for on Android.
Future<bool> hasGoogleMapsKey() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
  try {
    const channel = MethodChannel('last_orders/maps');
    return await channel.invokeMethod<bool>('hasKey') ?? false;
  } on MissingPluginException {
    return false;
  }
}

/// Google's satellite pictures with street names. Blank without a working key.
class SatelliteMap extends StatelessWidget {
  const SatelliteMap({
    super.key,
    required this.location,
    required this.showUser,
  });

  final GeoPoint location;
  final bool showUser;

  @override
  Widget build(BuildContext context) {
    final place = LatLng(location.latitude, location.longitude);
    return GoogleMap(
      initialCameraPosition: CameraPosition(target: place, zoom: 17),
      mapType: MapType.hybrid,
      myLocationEnabled: showUser,
      myLocationButtonEnabled: false,
      markers: {Marker(markerId: const MarkerId('place'), position: place)},
    );
  }
}
