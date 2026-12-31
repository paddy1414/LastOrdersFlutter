import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'async_view.dart';

/// The credit OpenStreetMap's licence asks for wherever its data is shown.
class OsmCredit extends StatelessWidget {
  const OsmCredit({super.key}) : _onMap = false;

  /// Small, for the corner of a map.
  const OsmCredit.onMap({super.key}) : _onMap = true;

  final bool _onMap;

  static final _page = Uri.parse('https://www.openstreetmap.org/copyright');

  Future<void> _open(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(_page, mode: LaunchMode.externalApplication);
    } on Exception {
      // Reported below.
    }
    if (!opened && context.mounted) showMessage(context, "Can't open $_page");
  }

  @override
  Widget build(BuildContext context) => _onMap
      ? ColoredBox(
          color: Colors.white70,
          child: InkWell(
            onTap: () => _open(context),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                '© OpenStreetMap contributors',
                style: TextStyle(color: Colors.black87, fontSize: 12),
              ),
            ),
          ),
        )
      : TextButton(
          onPressed: () => _open(context),
          child: const Text('Place details © OpenStreetMap contributors'),
        );
}
