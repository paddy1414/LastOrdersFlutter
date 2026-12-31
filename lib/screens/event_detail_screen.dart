import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import '../widgets/async_view.dart';
import '../widgets/bar_image.dart';
import '../widgets/map_tab.dart';
import 'web_screen.dart';

String eventTime(BuildContext context, Event event) {
  final format = MaterialLocalizations.of(context);
  final date = format.formatMediumDate(event.start);
  if (!event.hasTime) return date;
  final time = format.formatTimeOfDay(TimeOfDay.fromDateTime(event.start));
  return '$date, $time';
}

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.event});

  final Event event;

  /// In the browser, where people may already be logged in to buy tickets.
  Future<void> _openWeb(BuildContext context, Uri url) async {
    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }
    if (!opened && context.mounted) {
      showMessage(context, "Can't open the web page.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final place = [
      event.venue,
      event.address,
    ].where((part) => part.isNotEmpty).join(', ');
    final webUrl = webAddress(event.webUrl);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(event.title),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Details'),
              Tab(text: 'Map'),
            ],
          ),
        ),
        body: TabBarView(
          physics: const NeverScrollableScrollPhysics(),
          children: [
            ListView(
              children: [
                SizedBox(height: 220, child: BarImage(event.pictureUrl)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    event.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(eventTime(context, event)),
                ),
                if (place.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.place),
                    title: Text(place),
                  ),
                if (webUrl != null)
                  ListTile(
                    leading: const Icon(Icons.confirmation_number),
                    title: const Text('Tickets and details'),
                    onTap: () => _openWeb(context, webUrl),
                  ),
                if (event.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(event.description),
                  ),
                if (event.credit.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(
                      'Listing from ${event.credit}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
            // The list only loads events once location has been granted.
            MapTab(
              title: event.title,
              location: event.location,
              showUser: true,
            ),
          ],
        ),
      ),
    );
  }
}
