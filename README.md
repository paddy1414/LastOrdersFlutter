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

### Google Maps key

Create a key with the Maps SDK for Android and iOS enabled, and restrict it to
this app. Neither of these files is committed:

- Android: add `MAPS_API_KEY=...` to `android/local.properties`
- iOS: create `ios/Flutter/Secrets.xcconfig` containing `MAPS_API_KEY=...`

## Tests

    flutter analyze
    flutter test

To also check the app against a running server with a throwaway database:

    LIVE_API_URL=http://127.0.0.1:8090 flutter test test/live_api_test.dart

## Not done yet

- **Before going public:** host the server over HTTPS, credit the pub photos
  (see `PHOTO-CREDITS.md` in LastOrdersServer), and set up release signing in `android/app/build.gradle.kts`.
