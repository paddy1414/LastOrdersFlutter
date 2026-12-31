import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'data/api_client.dart';
import 'data/session.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'services.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient(baseUrl: apiBaseUrl);
  final session = Session(api, const SecureSessionStore())..restore();
  runApp(
    Services(
      api: api,
      session: session,
      child: LastOrdersApp(session: session),
    ),
  );
}

class LastOrdersApp extends StatefulWidget {
  const LastOrdersApp({super.key, required this.session});

  final Session session;

  @override
  State<LastOrdersApp> createState() => _LastOrdersAppState();
}

class _LastOrdersAppState extends State<LastOrdersApp> {
  final _navigator = GlobalKey<NavigatorState>();
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_closeScreensOnLogout);
  }

  @override
  void dispose() {
    widget.session.removeListener(_closeScreensOnLogout);
    super.dispose();
  }

  void _closeScreensOnLogout() {
    if (widget.session.user == null) {
      _navigator.currentState?.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Last Orders',
    navigatorKey: _navigator,
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    home: ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final Widget screen;
        if (!_splashDone || !widget.session.isRestored) {
          screen = SplashScreen(
            onDone: () => setState(() => _splashDone = true),
          );
        } else if (widget.session.user == null) {
          screen = const LoginScreen();
        } else {
          screen = const HomeScreen();
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: screen,
        );
      },
    ),
  );
}
