import 'package:shared_preferences/shared_preferences.dart';

class Session {
  static const _keyToken = 'auth_token';
  static const _keyLoggedIn = 'logged_in';

  /// Save admin login token
  static Future<void> save(String token) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_keyToken, token);
    await sp.setBool(_keyLoggedIn, true);
  }

  /// Get stored JWT token
  static Future<String?> getToken() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_keyToken);
  }

  /// Check if logged in
  static Future<bool> load() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_keyLoggedIn) ?? false;
  }

  /// Clear all session data (logout)
  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_keyToken);
    await sp.remove(_keyLoggedIn);
  }

  /// Clear token only (auto logout on 401)
  static Future<void> clearToken() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_keyToken);
    await sp.setBool(_keyLoggedIn, false);
  }
}
