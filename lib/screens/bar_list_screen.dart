import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/nearby.dart';
import '../services.dart';
import '../widgets/async_view.dart';
import '../widgets/bar_image.dart';
import '../widgets/stars.dart';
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
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: bars.length,
                  itemBuilder: (context, index) {
                    final bar = bars[index];
                    return ListTile(
                      leading: BarImage(
                        bar.item.pictureUrl,
                        width: 48,
                        height: 48,
                      ),
                      title: Text(bar.item.name),
                      subtitle: RatingLabel(bar.item.rating),
                      trailing: Text(bar.distanceLabel),
                      onTap: () => _open(bar, loaded.located),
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
