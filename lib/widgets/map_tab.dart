import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../data/api_client.dart';
import '../data/models.dart';
import '../services.dart';
import '../theme.dart';
import 'async_view.dart';
import 'osm_credit.dart';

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

  /// Null if the server has no satellite pictures.
  NetworkTileProvider? _satelliteTiles;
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
    final api = Services.of(context).api;
    try {
      if (!await api.hasSatellite() || !mounted) return;
    } on ApiException {
      // There is still the normal map.
      return;
    }
    setState(() {
      _satelliteTiles = NetworkTileProvider(headers: api.authorization);
    });
  }

  @override
  void dispose() {
    _satelliteTiles?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final location = widget.location;
    if (location == null) return const Message('No map location is available.');
    final place = LatLng(location.latitude, location.longitude);
    final user = _user;
    final satellite = _satellite ? _satelliteTiles : null;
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
          // A new layer, so the old pictures don't show through.
          key: ValueKey(satellite != null),
          urlTemplate: satellite == null
              ? mapTileUrl
              : Services.of(context).api.satelliteUrl,
          tileProvider: satellite,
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
        Align(
          alignment: Alignment.bottomRight,
          child: SafeArea(child: MapCredit(satellite: satellite != null)),
        ),
        if (_satelliteTiles != null)
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.tonal(
                onPressed: () => setState(() => _satellite = !_satellite),
                child: Text(_satellite ? 'Map view' : 'Satellite view'),
              ),
            ),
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
