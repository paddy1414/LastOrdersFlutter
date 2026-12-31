import 'package:material_ui/material_ui.dart';

import '../services.dart';
import 'bar_list_screen.dart';
import 'event_list_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      appBar: AppBar(title: const Text('Last Orders')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () => open(const ProfileScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.local_bar),
            title: const Text('Bars around you'),
            onTap: () => open(const BarListScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: const Text('Events'),
            onTap: () => open(const EventListScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log out'),
            onTap: Services.of(context).session.logout,
          ),
        ],
      ),
    );
  }
}
