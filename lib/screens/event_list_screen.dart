import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import '../data/models.dart';
import '../data/nearby.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/bar_cover.dart';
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
    final here = await services.location.current();
    if (here == null) {
      throw const ApiException('Turn on location to find events near you.');
    }
    final events = await services.api.events(here);
    return [
      for (final event in events) Nearby.from(here, event, event.location),
    ];
  }

  Future<void> _refresh() async {
    final next = _load();
    setState(() {
      _events = next;
    });
    // AsyncView reports the error; the refresh indicator only needs the end.
    await next.then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Events')),
    body: AsyncView(
      future: _events,
      onRetry: _refresh,
      builder: (context, events) => events.isEmpty
          ? Message(
              'No events found near you.',
              action: FilledButton(
                onPressed: _refresh,
                child: const Text('Check again'),
              ),
            )
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: events.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _EventCard(events[index]),
              ),
            ),
    ),
  );
}

class _EventCard extends StatelessWidget {
  const _EventCard(this.event);

  final Nearby<Event> event;

  @override
  Widget build(BuildContext context) {
    final item = event.item;
    return Card.filled(
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => EventDetailScreen(event: item),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            spacing: 14,
            children: [
              _DateBadge(item.start),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (item.venue.isNotEmpty) Text(item.venue),
                    Text(eventTime(context, item)),
                  ],
                ),
              ),
              if (event.distanceLabel.isNotEmpty) Pill(event.distanceLabel),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge(this.date);

  static const _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', //
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];

  final DateTime date;

  // The full date is in the text beside it.
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      constraints: const BoxConstraints(minWidth: 60),
      decoration: BoxDecoration(
        gradient: indigoGradient,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _months[date.month - 1],
            style: const TextStyle(
              color: gold,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${date.day}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}
