import 'package:shared_preferences/shared_preferences.dart';

/// Small key/value store (server address, signed-in user).
class Storage {
  Future<String?> read(String key) async => (await SharedPreferences.getInstance()).getString(key);
  Future<void> write(String key, String value) async => (await SharedPreferences.getInstance()).setString(key, value);
  Future<void> remove(String key) async => (await SharedPreferences.getInstance()).remove(key);
}
