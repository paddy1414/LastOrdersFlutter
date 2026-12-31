/// Base URL of the PHP API. Override with
/// `--dart-define=API_BASE_URL=https://example.com`.
///
/// The default is how the Android emulator reaches the host machine.
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://192.168.50.90:8090',
);
