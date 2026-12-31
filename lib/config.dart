/// Base URL of the PHP API. Override with
/// `--dart-define=API_BASE_URL=https://example.com`.
///
/// The default is how the Android emulator reaches the host machine.
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080',
);
