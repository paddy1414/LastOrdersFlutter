import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/nearby.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets/async_view.dart';
import '../widgets/bar_cover.dart';
import '../widgets/osm_credit.dart';
import '../widgets/stars.dart';
import 'bar_detail_screen.dart';

typedef _Loaded = ({List<Nearby<Bar>> bars, bool located, bool complete});

class BarListScreen extends StatefulWidget {
  const BarListScreen(this.kind, {super.key});

  final PlaceKind kind;

  @override
  State<BarListScreen> createState() => _BarListScreenState();
}

class _BarListScreenState extends State<BarListScreen> {
  late Future<_Loaded> _loaded = _load();
  final _search = TextEditingController();
  bool _byRating = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<_Loaded> _load() async {
    final services = Services.of(context);
    final search = _search.text.trim();
    final here = await services.location.current();
    if (here == null) {
      final saved = await services.api.savedPlaces(widget.kind);
      final wanted = search.toLowerCase();
      return (
        bars: [
          for (final bar in saved)
            if (bar.name.toLowerCase().contains(wanted)) Nearby(bar, null),
        ],
        located: false,
        complete: true,
      );
    }
    final found = await services.api.places(widget.kind, here, search: search);
    return (
      bars: sortByDistance(found.places, here, (bar) => bar.location),
      located: true,
      complete: found.complete,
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
      title: Text(widget.kind.title),
      actions: [
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => setState(() => _byRating = !_byRating),
          icon: const Icon(Icons.sort),
          label: Text(_byRating ? 'Rating' : 'Distance'),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            key: const Key('search'),
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _refresh(),
            decoration: InputDecoration(
              hintText: widget.kind.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: ListenableBuilder(
                listenable: _search,
                builder: (context, _) => _search.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _search.clear();
                          _refresh();
                        },
                      ),
              ),
            ),
          ),
        ),
        Expanded(
          child: AsyncView(
            future: _loaded,
            onRetry: _refresh,
            builder: (context, loaded) => _list(loaded),
          ),
        ),
      ],
    ),
  );

  Widget _list(_Loaded loaded) {
    final bars = _byRating ? sortByRating(loaded.bars) : loaded.bars;
    return Column(
      children: [
        if (!loaded.located)
          const ListTile(
            leading: Icon(Icons.location_off),
            title: Text('Turn on location to see everything near you.'),
          ),
        if (!loaded.complete)
          const ListTile(
            leading: Icon(Icons.cloud_off),
            title: Text("Can't reach OpenStreetMap, so some are missing."),
          ),
        if (bars.isEmpty)
          Expanded(child: Message(widget.kind.noneFound))
        else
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
                  void open() => _open(bar, loaded.located);
                  return MergeSemantics(
                    child: bar.item.pictureUrl.isEmpty
                        ? _SmallCard(bar, onTap: open)
                        : _PhotoCard(bar, onTap: open),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard(this.bar, {required this.onTap});

  final Nearby<Bar> bar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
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
            child: InkWell(onTap: onTap),
          ),
        ),
      ],
    ),
  );
}

/// Most places have no photo, so these take less room.
class _SmallCard extends StatelessWidget {
  const _SmallCard(this.bar, {required this.onTap});

  final Nearby<Bar> bar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final item = bar.item;
    return Card.filled(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: indigo,
          foregroundColor: gold,
          child: Icon(placeIcon(item.kind)),
        ),
        title: Text(item.name),
        subtitle: item.address.isEmpty && item.rating.count == 0
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.address.isNotEmpty)
                    Text(
                      item.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (item.rating.count > 0) RatingLabel(item.rating),
                ],
              ),
        trailing: bar.distanceLabel.isEmpty ? null : Pill(bar.distanceLabel),
        onTap: onTap,
      ),
    );
  }
}
