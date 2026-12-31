import 'package:material_ui/material_ui.dart';

import '../services.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Services.of(context).session.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? null
          : ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: Text('${user.firstName} ${user.lastName}'),
                  subtitle: const Text('Name'),
                ),
                ListTile(
                  leading: const Icon(Icons.email),
                  title: Text(user.email),
                  subtitle: const Text('Email'),
                ),
              ],
            ),
    );
  }
}
