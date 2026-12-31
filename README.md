# Last Orders

Flutter version of [LastOrdersApp](https://github.com/paddy1414/LastOrdersApp):
find bars near you, see them on a map, and rate and comment on them. Android and
iOS, with a PHP and MySQL/MariaDB backend in `backend/`.

## Run the backend

Needs PHP 8.1+ (8.5+ for the tests) with `pdo_mysql`, and MySQL 8.0.16+ or MariaDB 10.5+.

1. Create an empty `lastorders` database and a user with access to it.
2. Load `backend/schema.sql`, then optionally `backend/sample_data.sql` (made-up bars).
3. Copy `backend/config.example.php` to `backend/config.php` and fill it in.
4. Start it: `php -S 0.0.0.0:8080 -t backend/public`

For Apache, point the document root at `backend/public`, so `config.php` and
`src/` are never served.

## Run the app

    flutter pub get
    flutter run

The default server is `http://10.0.2.2:8080`, which is your computer as seen from
the Android emulator. For anything else:

    flutter run --dart-define=API_BASE_URL=http://192.168.1.6:8080

Release builds on Android need an `https://` server.

### Google Maps key

Create a key with the Maps SDK for Android and iOS enabled, and restrict it to
this app. Neither of these files is committed:

- Android: add `MAPS_API_KEY=...` to `android/local.properties`
- iOS: create `ios/Flutter/Secrets.xcconfig` containing `MAPS_API_KEY=...`

## Tests

    flutter analyze
    flutter test

These need a running backend. Use a throwaway database, freshly loaded with
`schema.sql` and `sample_data.sql` for the first one:

    php backend/tests/api_test.php http://127.0.0.1:8080
    LIVE_API_URL=http://127.0.0.1:8080 flutter test test/live_api_test.dart

## Not done yet

- **Events:** the original used Eventful, which has shut down. The screens are
  built; implement `EventsSource` for a new provider to fill them.
- **Before going public:** add rate limiting to login and registration, host the
  API over HTTPS, and set up release signing in `android/app/build.gradle.kts`.
