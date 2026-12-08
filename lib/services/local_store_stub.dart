class LocalStorePlatform {
  static final Map<String, String> _store = {};

  static void setString(String key, String value) {
    _store[key] = value;
  }

  static String? getString(String key) {
    return _store[key];
  }

  static void remove(String key) {
    _store.remove(key);
  }
}
