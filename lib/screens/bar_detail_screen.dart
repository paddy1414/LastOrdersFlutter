import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/api_client.dart';
import '../data/models.dart';
import '../services.dart';
import '../widgets/async_view.dart';
import '../widgets/bar_cover.dart';
import '../widgets/map_tab.dart';
import '../widgets/stars.dart';
import 'comments_tab.dart';
import 'web_screen.dart';

class BarDetailScreen extends StatelessWidget {
  const BarDetailScreen({super.key, required this.bar, required this.showUser});

  final Bar bar;
  final bool showUser;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Scaffold(
      appBar: AppBar(
        title: Text(bar.name),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Profile'),
            Tab(text: 'Map'),
            Tab(text: 'Comments'),
          ],
        ),
      ),
      body: TabBarView(
        // Swiping would fight with panning the map.
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _ProfileTab(bar),
          MapTab(location: bar.location, showUser: showUser),
          CommentsTab(bar: bar),
        ],
      ),
    ),
  );
}

class _ProfileTab extends StatefulWidget {
  const _ProfileTab(this.bar);

  final Bar bar;

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab>
    with AutomaticKeepAliveClientMixin {
  late Rating _rating = widget.bar.rating;
  late String _pictureUrl = widget.bar.pictureUrl;
  late String _pictureCredit = widget.bar.pictureCredit;
  int _stars = 0;
  bool _busy = false;
  bool _uploading = false;

  @override
  bool get wantKeepAlive => true;

  Future<void> _rate(int stars) async {
    final previous = _stars;
    setState(() {
      _stars = stars;
      _busy = true;
    });
    try {
      final rating = await Services.of(context).api.rate(widget.bar, stars);
      if (!mounted) return;
      setState(() => _rating = rating);
      showMessage(context, 'Rating posted');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _stars = previous);
      showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addPhoto() async {
    final services = Services.of(context);
    final camera = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take a photo'),
              onTap: () => Navigator.of(context).pop(true),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from your photos'),
              onTap: () => Navigator.of(context).pop(false),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Text('Everyone can see it, with your first name.'),
            ),
          ],
        ),
      ),
    );
    if (camera == null || !mounted) return;
    setState(() => _uploading = true);
    try {
      final photo = await services.photos.pick(camera: camera);
      if (photo == null) return;
      final added = await services.api.addPhoto(widget.bar, photo);
      if (!mounted) return;
      setState(() {
        _pictureUrl = added.url;
        _pictureCredit = added.credit;
      });
      showMessage(context, 'Photo added');
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } on PlatformException {
      // Such as when the user doesn't allow the camera.
      if (mounted) showMessage(context, "Can't get a photo from there.");
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _call() async {
    final number = widget.bar.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'tel', path: number));
    } on Exception {
      opened = false;
    }
    if (!opened && mounted) showMessage(context, "Can't make calls here.");
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final bar = widget.bar;
    final webUrl = webAddress(bar.webUrl);
    return ListView(
      children: [
        BarCover(
          bar: bar,
          rating: _rating,
          pictureUrl: _pictureUrl,
          height: 260,
        ),
        if (_pictureCredit.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Text(
              _pictureCredit,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        Card.filled(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              children: [
                Text(
                  _stars == 0 ? 'Been here? Rate it' : 'Your rating',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                StarInput(value: _stars, onChanged: _busy ? null : _rate),
                TextButton.icon(
                  onPressed: _uploading ? null : _addPhoto,
                  icon: const Icon(Icons.add_a_photo),
                  label: Text(_uploading ? 'Adding photo…' : 'Add a photo'),
                ),
              ],
            ),
          ),
        ),
        if (bar.address.isNotEmpty)
          ListTile(leading: const Icon(Icons.place), title: Text(bar.address)),
        if (bar.phone.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.phone),
            title: Text(bar.phone),
            onTap: _call,
          ),
        if (bar.openingHours.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(bar.openingHours),
          ),
        if (bar.wheelchairAccessible)
          const ListTile(
            leading: Icon(Icons.accessible),
            title: Text('Wheelchair accessible'),
          ),
        if (webUrl != null)
          ListTile(
            leading: const Icon(Icons.public),
            title: const Text('Web page'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => WebScreen(title: bar.name, url: webUrl),
              ),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
