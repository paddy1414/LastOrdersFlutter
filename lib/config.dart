/// Base URL of the PHP API. Override with
/// `--dart-define=API_BASE_URL=https://example.com`.
///
/// The default is how the Android emulator reaches the host machine.
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://192.168.50.90:8090',
);

/// Where the maps come from. To change it for one build, use
/// `--dart-define=MAP_TILE_URL=...`. Check the rules of any other server first.
const mapTileUrl = String.fromEnvironment(
  'MAP_TILE_URL',
  defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
);
