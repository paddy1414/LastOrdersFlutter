import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import '../data/models.dart';
import '../data/nearby.dart';
import '../services.dart';
import '../widgets/async_view.dart';
import 'event_detail_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  late Future<List<Nearby<Event>>> _events = _load();

  Future<List<Nearby<Event>>> _load() async {
    final services = Services.of(context);
    if (!services.events.isAvailable) return const [];
    final here = await services.location.current();
    if (here == null) {
      throw const ApiException('Turn on location to find events near you.');
    }
    final events = await services.events.near(here);
    return sortByDistance(events, here, (event) => event.location);
  }

  void _reload() {
    final next = _load();
    setState(() {
      _events = next;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Events')),
    body: !Services.of(context).events.isAvailable
        ? const Message("Event listings aren't available yet.")
        : AsyncView(
            future: _events,
            onRetry: _reload,
            builder: (context, events) => events.isEmpty
                ? const Message('No events found near you.')
                : ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return ListTile(
                        title: Text(event.item.title),
                        subtitle: Text(eventTime(context, event.item.start)),
                        trailing: Text(event.distanceLabel),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                EventDetailScreen(event: event.item),
                          ),
                        ),
                      );
                    },
                  ),
          ),
  );
}
