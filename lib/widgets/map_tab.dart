import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../data/models.dart';
import '../services.dart';
import '../theme.dart';
import 'async_view.dart';
import 'osm_credit.dart';
import 'satellite_map.dart';

/// Shows a place, and the user if their location is known.
class MapTab extends StatefulWidget {
  const MapTab({super.key, required this.location, required this.showUser});

  final GeoPoint? location;

  /// Only true once location permission has been granted.
  final bool showUser;

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> with AutomaticKeepAliveClientMixin {
  GeoPoint? _user;
  bool _canShowSatellite = false;
  bool _satellite = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (widget.location == null) return;
    if (widget.showUser) _findUser();
    _checkForSatellite();
  }

  Future<void> _findUser() async {
    final user = await Services.of(context).location.current();
    if (mounted) setState(() => _user = user);
  }

  Future<void> _checkForSatellite() async {
    final canShow = await hasGoogleMapsKey();
    if (mounted) setState(() => _canShowSatellite = canShow);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final location = widget.location;
    if (location == null) return const Message('No map location is available.');
    return Stack(
      children: [
        Positioned.fill(
          child: _satellite
              ? SatelliteMap(location: location, showUser: widget.showUser)
              : _streets(location),
        ),
        if (_canShowSatellite)
          Positioned(
            left: 12,
            top: 12,
            child: FilledButton.tonal(
              onPressed: () => setState(() => _satellite = !_satellite),
              child: Text(_satellite ? 'Map view' : 'Satellite view'),
            ),
          ),
      ],
    );
  }

  Widget _streets(GeoPoint location) {
    final place = LatLng(location.latitude, location.longitude);
    final user = _user;
    return FlutterMap(
      options: MapOptions(
        initialCenter: place,
        initialZoom: 16,
        minZoom: 3,
        maxZoom: 19,
        // Turning the map by accident is easy and hard to undo.
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: mapTileUrl,
          maxNativeZoom: 19,
          // OpenStreetMap blocks apps that don't say who they are.
          userAgentPackageName: 'com.pdesigns.last_orders',
        ),
        MarkerLayer(
          markers: [
            if (user != null)
              Marker(
                point: LatLng(user.latitude, user.longitude),
                width: 20,
                height: 20,
                child: const _UserDot(),
              ),
            Marker(
              point: place,
              width: 48,
              height: 48,
              // The tip of the pin is on the place.
              alignment: Alignment.topCenter,
              child: const Icon(
                Icons.location_on,
                size: 48,
                color: indigo,
                semanticLabel: 'The place',
              ),
            ),
          ],
        ),
        const Align(
          alignment: Alignment.bottomRight,
          child: SafeArea(child: OsmCredit.onMap()),
        ),
      ],
    );
  }
}

class _UserDot extends StatelessWidget {
  const _UserDot();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'You',
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4)],
      ),
    ),
  );
}
