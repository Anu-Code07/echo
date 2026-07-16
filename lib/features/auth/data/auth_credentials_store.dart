import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthCredentialsStore {
  AuthCredentialsStore({SharedPreferences? prefs, FlutterSecureStorage? secureStorage})
      : _prefs = prefs,
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const _emailKey = 'echo_saved_email';

  final SharedPreferences? _prefs;
  final FlutterSecureStorage _secureStorage;

  Future<String?> readEmail() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  Future<String?> readPassword() => _secureStorage.read(key: 'echo_saved_password');

  Future<void> save({required String email, required String password}) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, email.trim());
    await _secureStorage.write(key: 'echo_saved_password', value: password);
  }

  Future<void> clear() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await _secureStorage.delete(key: 'echo_saved_password');
  }
}
