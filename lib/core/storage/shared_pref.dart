import 'package:shared_preferences/shared_preferences.dart';

class SharedPref {
  final SharedPreferences _preferences;

  SharedPref(this._preferences);

  // ---------------------------------------------------------------------------
  // String
  // ---------------------------------------------------------------------------

  String? getString(String key) {
    return _preferences.getString(key);
  }

  Future<bool> setString(String key, String value) {
    return _preferences.setString(key, value);
  }

  // ---------------------------------------------------------------------------
  // Bool
  // ---------------------------------------------------------------------------

  bool? getBool(String key) {
    return _preferences.getBool(key);
  }

  Future<bool> setBool(String key, bool value) {
    return _preferences.setBool(key, value);
  }

  // ---------------------------------------------------------------------------
  // Int
  // ---------------------------------------------------------------------------

  int? getInt(String key) {
    return _preferences.getInt(key);
  }

  Future<bool> setInt(String key, int value) {
    return _preferences.setInt(key, value);
  }

  // ---------------------------------------------------------------------------
  // Double
  // ---------------------------------------------------------------------------

  double? getDouble(String key) {
    return _preferences.getDouble(key);
  }

  Future<bool> setDouble(String key, double value) {
    return _preferences.setDouble(key, value);
  }

  // ---------------------------------------------------------------------------
  // String List
  // ---------------------------------------------------------------------------

  List<String>? getStringList(String key) {
    return _preferences.getStringList(key);
  }

  Future<bool> setStringList(
    String key,
    List<String> value,
  ) {
    return _preferences.setStringList(key, value);
  }

  // ---------------------------------------------------------------------------
  // Generic
  // ---------------------------------------------------------------------------

  bool containsKey(String key) {
    return _preferences.containsKey(key);
  }

  Future<bool> remove(String key) {
    return _preferences.remove(key);
  }

  Future<bool> clear() {
    return _preferences.clear();
  }
}