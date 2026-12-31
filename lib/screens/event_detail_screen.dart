import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../widgets/map_tab.dart';

String eventTime(BuildContext context, DateTime start) {
  final format = MaterialLocalizations.of(context);
  final time = format.formatTimeOfDay(TimeOfDay.fromDateTime(start));
  return '${format.formatMediumDate(start)}, $time';
}

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final place = [
      event.address,
      event.city,
      event.region,
      event.country,
    ].where((part) => part.isNotEmpty).join(', ');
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
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(eventTime(context, event.start)),
                ),
                if (place.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.place),
                    title: Text(place),
                  ),
                if (event.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(event.description),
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
