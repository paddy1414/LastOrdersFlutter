import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../services.dart';
import '../theme.dart';
import '../widgets/bell.dart';
import 'bar_list_screen.dart';
import 'event_list_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static String _greeting(int hour) => switch (hour) {
    >= 5 && < 12 => 'Good morning',
    >= 12 && < 18 => 'Good afternoon',
    _ => 'Good evening',
  };

  @override
  Widget build(BuildContext context) {
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));
    final session = Services.of(context).session;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          BrandHeader(
            title:
                '${_greeting(DateTime.now().hour)}, '
                '${session.user?.firstName ?? ''}',
            subtitle: 'Where to tonight?',
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 12,
              children: [
                _HomeCard(
                  icon: Icons.local_bar,
                  title: PlaceKind.bar.title,
                  subtitle: 'Find, rate and talk about pubs',
                  onTap: () => open(const BarListScreen(PlaceKind.bar)),
                ),
                _HomeCard(
                  icon: Icons.restaurant,
                  title: PlaceKind.restaurant.title,
                  subtitle: 'Find somewhere to eat',
                  onTap: () => open(const BarListScreen(PlaceKind.restaurant)),
                ),
                _HomeCard(
                  icon: Icons.event,
                  title: 'Events',
                  subtitle: "What's coming up near you",
                  onTap: () => open(const EventListScreen()),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () => open(const ProfileScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log out'),
            onTap: session.logout,
          ),
        ],
      ),
    );
  }
}

/// The bell and a title on indigo, at the top of the home and login screens.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: indigoGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 12, 28),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const Bell(size: 112, color: gold),
            ],
          ),
        ),
      ),
    ),
  );
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card.filled(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: indigo,
        foregroundColor: gold,
        child: Icon(icon, size: 28),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleLarge),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}
