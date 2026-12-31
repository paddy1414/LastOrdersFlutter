import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/nearby.dart';
import '../services.dart';
import '../widgets/async_view.dart';
import '../widgets/bar_cover.dart';
import '../widgets/osm_credit.dart';
import 'bar_detail_screen.dart';

typedef _Loaded = ({List<Nearby<Bar>> bars, bool located});

class BarListScreen extends StatefulWidget {
  const BarListScreen({super.key});

  @override
  State<BarListScreen> createState() => _BarListScreenState();
}

class _BarListScreenState extends State<BarListScreen> {
  late Future<_Loaded> _loaded = _load();
  bool _byRating = false;

  Future<_Loaded> _load() async {
    final services = Services.of(context);
    // Fetch both at once. LocationService never throws.
    final location = services.location.current();
    final bars = await services.api.bars();
    final here = await location;
    return (
      bars: sortByDistance(bars, here, (bar) => bar.location),
      located: here != null,
    );
  }

  Future<void> _refresh() async {
    final next = _load();
    setState(() {
      _loaded = next;
    });
    // AsyncView reports the error; the refresh indicator only needs the end.
    await next.then((_) {}, onError: (_) {});
  }

  Future<void> _open(Nearby<Bar> bar, bool located) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BarDetailScreen(bar: bar.item, showUser: located),
      ),
    );
    // Pick up a rating the user may have just left.
    if (mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Bars around you'),
      actions: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => setState(() => _byRating = !_byRating),
          icon: const Icon(Icons.sort),
          label: Text(_byRating ? 'Rating' : 'Distance'),
        ),
      ],
    ),
    body: AsyncView(
      future: _loaded,
      onRetry: _refresh,
      builder: (context, loaded) {
        if (loaded.bars.isEmpty) return const Message('No bars found.');
        final bars = _byRating ? sortByRating(loaded.bars) : loaded.bars;
        return Column(
          children: [
            if (!loaded.located)
              const ListTile(
                leading: Icon(Icons.location_off),
                title: Text('Turn on location to see distances.'),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  itemCount: bars.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    if (index == bars.length) return const OsmCredit();
                    final bar = bars[index];
                    return MergeSemantics(
                      child: Card(
                        child: Stack(
                          children: [
                            BarCover(
                              bar: bar.item,
                              rating: bar.item.rating,
                              distanceLabel: bar.distanceLabel,
                            ),
                            // On top, so the ripple shows over the photo.
                            Positioned.fill(
                              child: Material(
                                type: MaterialType.transparency,
                                child: InkWell(
                                  onTap: () => _open(bar, loaded.located),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
