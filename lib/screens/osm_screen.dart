import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import '../data/models.dart';
import '../data/nearby.dart';
import '../services.dart';
import '../widgets/async_view.dart';
import '../widgets/osm_credit.dart';

typedef _Found = ({List<Nearby<OsmPlace>> places, bool located});

/// Lets an admin add bars around them from OpenStreetMap.
class OsmScreen extends StatefulWidget {
  const OsmScreen({super.key});

  @override
  State<OsmScreen> createState() => _OsmScreenState();
}

class _OsmScreenState extends State<OsmScreen> {
  static const _distances = [1, 2, 5, 10];

  /// The most the server lists or adds at once.
  static const _limit = 100;

  int _kilometres = 2;
  late Future<_Found> _found = _search();
  final _chosen = <String>{};
  bool _adding = false;

  Future<_Found> _search() async {
    final services = Services.of(context);
    final here = await services.location.current();
    if (here == null) return (places: <Nearby<OsmPlace>>[], located: false);
    final places = await services.api.osmPlaces(here, _kilometres);
    return (
      places: sortByDistance(places, here, (place) => place.location),
      located: true,
    );
  }

  void _searchAgain() => setState(() {
    _chosen.clear();
    _found = _search();
  });

  Future<void> _add() async {
    final api = Services.of(context).api;
    setState(() => _adding = true);
    String message;
    try {
      final added = await api.addOsmPlaces(_chosen.toList());
      message = added == 1 ? 'Added 1 bar.' : 'Added $added bars.';
    } on ApiException catch (error) {
      message = error.message;
    }
    if (!mounted) return;
    showMessage(context, message);
    _adding = false;
    _searchAgain();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add bars')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              for (final distance in _distances)
                ButtonSegment(value: distance, label: Text('$distance km')),
            ],
            selected: {_kilometres},
            onSelectionChanged: _adding
                ? null
                : (selection) {
                    _kilometres = selection.first;
                    _searchAgain();
                  },
          ),
        ),
        Expanded(
          child: AsyncView(
            future: _found,
            onRetry: _searchAgain,
            builder: (context, found) => _results(found),
          ),
        ),
      ],
    ),
  );

  Widget _results(_Found found) {
    if (!found.located) {
      return Message(
        'Turn on location to find bars near you.',
        action: FilledButton(
          onPressed: _searchAgain,
          child: const Text('Try again'),
        ),
      );
    }
    final places = found.places;
    if (places.isEmpty) {
      return Message('No new bars within $_kilometres km.');
    }
    final all = _chosen.length == places.length;
    return Column(
      children: [
        CheckboxListTile(
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            places.length == _limit
                ? 'Select all (the nearest $_limit)'
                : 'Select all (${places.length})',
          ),
          tristate: true,
          value: all ? true : (_chosen.isEmpty ? false : null),
          onChanged: _adding
              ? null
              : (_) => setState(() {
                  _chosen.clear();
                  if (!all) _chosen.addAll(places.map((p) => p.item.id));
                }),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: places.length + 1,
            itemBuilder: (context, index) {
              if (index == places.length) return const OsmCredit();
              final place = places[index];
              final id = place.item.id;
              return CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(place.item.name),
                subtitle: place.item.address.isEmpty
                    ? null
                    : Text(place.item.address),
                secondary: Text(place.distanceLabel),
                value: _chosen.contains(id),
                onChanged: _adding
                    ? null
                    : (chosen) => setState(
                        () => chosen! ? _chosen.add(id) : _chosen.remove(id),
                      ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _adding || _chosen.isEmpty ? null : _add,
                child: Text(
                  _adding
                      ? 'Adding…'
                      : _chosen.isEmpty
                      ? 'Choose bars to add'
                      : 'Add ${_chosen.length}',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
