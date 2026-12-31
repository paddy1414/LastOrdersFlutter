import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import 'async_view.dart';

class MapTab extends StatefulWidget {
  const MapTab({
    super.key,
    required this.title,
    required this.location,
    required this.showUser,
    this.snippet = '',
  });

  final String title;
  final String snippet;
  final GeoPoint? location;

  /// Only true once location permission has been granted.
  final bool showUser;

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> with AutomaticKeepAliveClientMixin {
  bool _satellite = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final location = widget.location;
    if (location == null) return const Message('No map location is available.');
    final target = LatLng(location.latitude, location.longitude);
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: target, zoom: 14),
          mapType: _satellite ? MapType.satellite : MapType.normal,
          myLocationEnabled: widget.showUser,
          myLocationButtonEnabled: widget.showUser,
          markers: {
            Marker(
              markerId: const MarkerId('place'),
              position: target,
              icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueRose,
              ),
              infoWindow: InfoWindow(
                title: widget.title,
                snippet: widget.snippet,
              ),
            ),
          },
        ),
        Positioned(
          left: 12,
          top: 12,
          child: FilledButton.tonal(
            onPressed: () => setState(() => _satellite = !_satellite),
            child: Text(_satellite ? 'Normal view' : 'Satellite view'),
          ),
        ),
      ],
    );
  }
}
