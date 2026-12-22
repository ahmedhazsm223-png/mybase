// The ONLY file that imports shared_preferences.
import 'package:shared_preferences/shared_preferences.dart';

/// Small, non-secret settings (theme, language, flags).
abstract interface class KeyValueStorage {
  String? getString(String key);
  Future<void> setString(String key, String value);
  int? getInt(String key);
  Future<void> setInt(String key, int value);
  bool? getBool(String key);
  Future<void> setBool(String key, bool value);
  double? getDouble(String key);
  Future<void> setDouble(String key, double value);
  List<String>? getStringList(String key);
  Future<void> setStringList(String key, List<String> value);
  Future<void> remove(String key);
  Future<void> clear();
}

class SharedPrefsStorage implements KeyValueStorage {
  SharedPrefsStorage._(this._p);

  /// Call once in main() before runApp.
  static Future<SharedPrefsStorage> create() async =>
      SharedPrefsStorage._(await SharedPreferences.getInstance());

  final SharedPreferences _p;

  @override
  String? getString(String key) => _p.getString(key);
  @override
  Future<void> setString(String key, String value) => _p.setString(key, value);
  @override
  int? getInt(String key) => _p.getInt(key);
  @override
  Future<void> setInt(String key, int value) => _p.setInt(key, value);
  @override
  bool? getBool(String key) => _p.getBool(key);
  @override
  Future<void> setBool(String key, bool value) => _p.setBool(key, value);
  @override
  double? getDouble(String key) => _p.getDouble(key);
  @override
  Future<void> setDouble(String key, double value) => _p.setDouble(key, value);
  @override
  List<String>? getStringList(String key) => _p.getStringList(key);
  @override
  Future<void> setStringList(String key, List<String> value) =>
      _p.setStringList(key, value);
  @override
  Future<void> remove(String key) => _p.remove(key);
  @override
  Future<void> clear() => _p.clear();
}
