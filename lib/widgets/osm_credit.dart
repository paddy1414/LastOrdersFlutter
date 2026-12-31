import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'async_view.dart';

/// The credit OpenStreetMap's licence asks for wherever its data is shown.
class OsmCredit extends StatelessWidget {
  const OsmCredit({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => _open(context, _osmPage),
    child: const Text('Place details © OpenStreetMap contributors'),
  );
}

/// The credit for the map or satellite pictures, for the corner of a map.
class MapCredit extends StatelessWidget {
  const MapCredit({super.key, required this.satellite});

  final bool satellite;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.white70,
    child: InkWell(
      onTap: () => _open(context, satellite ? _esriPage : _osmPage),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          satellite
              ? 'Powered by Esri | Esri, Vantor, GeoEye, Earthstar Geographics, '
                    'CNES/Airbus DS, USDA, USGS, AeroGRID, IGN, and the GIS '
                    'User Community'
              : '© OpenStreetMap contributors',
          style: const TextStyle(color: Colors.black87, fontSize: 12),
        ),
      ),
    ),
  );
}

final _osmPage = Uri.parse('https://www.openstreetmap.org/copyright');
final _esriPage = Uri.parse('https://www.esri.com');

Future<void> _open(BuildContext context, Uri page) async {
  var opened = false;
  try {
    opened = await launchUrl(page, mode: LaunchMode.externalApplication);
  } on Exception {
    // Reported below.
  }
  if (!opened && context.mounted) showMessage(context, "Can't open $page");
}
