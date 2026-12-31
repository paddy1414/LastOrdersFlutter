# Last Orders

Flutter version of [LastOrdersApp](https://github.com/paddy1414/LastOrdersApp):
find bars and events near you, see them on a map, and rate and comment on them.
Android and iOS.

The server is [LastOrdersServer](https://github.com/paddy1414/LastOrdersServer).
Start that first. The older PHP version in `backend/` has no events.

## Run the app

    flutter pub get
    flutter run

The default server address is in `lib/config.dart`. To use another one:

    flutter run --dart-define=API_BASE_URL=http://192.168.1.6:8090

Release builds on Android need an `https://` server.

Debug builds print every server reply to this console, on lines starting `[api]`.

### Maps

The satellite view uses Google Maps, on Android only. For it to show, create a key for the Maps SDK for Android, and
add `MAPS_API_KEY=...` to `android/local.properties`. Restrict it to `com.pdesigns.last_orders` and your signing
certificate, as anyone can read it from the app.

The normal map comes from OpenStreetMap and needs no key. Its [tile policy](https://operations.osmfoundation.org/policies/tiles/)
allows normal viewing, but not downloading areas for offline use, and gives no guarantees. For heavy use, point
`MAP_TILE_URL` in `lib/config.dart` at a paid provider.

## Tests

    flutter analyze
    flutter test

To also check the app against a running server with a throwaway database:

    LIVE_API_URL=http://127.0.0.1:8090 flutter test test/live_api_test.dart

## Not done yet

- **Before going public:** host the server over HTTPS, credit the pub photos
  (see `PHOTO-CREDITS.md` in LastOrdersServer), and set up release signing in `android/app/build.gradle.kts`.
