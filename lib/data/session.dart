import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api_client.dart';
import 'models.dart';

/// Where the login is kept between launches.
abstract interface class SessionStore {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> clear();
}

class SecureSessionStore implements SessionStore {
  const SecureSessionStore();

  static const _storage = FlutterSecureStorage();
  static const _key = 'session';

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String value) => _storage.write(key: _key, value: value);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// The logged-in user. The password is never stored, only the server's token.
class Session extends ChangeNotifier {
  Session(this._api, this._store) {
    _api.onSessionExpired = _forget;
  }

  final ApiClient _api;
  final SessionStore _store;

  User? _user;
  bool _restored = false;

  User? get user => _user;

  /// False until [restore] has finished.
  bool get isRestored => _restored;

  Future<void> restore() async {
    try {
      final saved = await _store.read();
      if (saved != null) {
        final json = jsonDecode(saved) as Map<String, dynamic>;
        final user = User.fromJson(json['user'] as Map<String, dynamic>);
        _api.token = json['token'] as String;
        _user = user;
      }
    } catch (error) {
      // Unreadable storage just means logging in again.
      debugPrint('Could not restore session: $error');
    }
    _restored = true;
    notifyListeners();
  }

  Future<void> login(String email, String password) async =>
      _start(await _api.login(email, password));

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async => _start(
    await _api.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    ),
  );

  Future<void> logout() async {
    // Tell the server, but log out here even if it can't be reached.
    final request = _api.logout();
    await _forget();
    try {
      await request;
    } on ApiException catch (error) {
      debugPrint('Server logout failed: $error');
    }
  }

  Future<void> _start(Login login) async {
    _api.token = login.token;
    _user = login.user;
    notifyListeners();
    try {
      await _store.write(
        jsonEncode({'token': login.token, 'user': login.user.toJson()}),
      );
    } catch (error) {
      debugPrint('Could not save session: $error');
    }
  }

  Future<void> _forget() async {
    _api.token = null;
    _user = null;
    notifyListeners();
    try {
      await _store.clear();
    } catch (error) {
      debugPrint('Could not clear session: $error');
    }
  }
}
