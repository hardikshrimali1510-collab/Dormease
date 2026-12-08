import 'local_store_stub.dart'
    if (dart.library.html) 'local_store_web.dart';

class LocalStore {
  static void setString(String key, String value) {
    LocalStorePlatform.setString(key, value);
  }

  static String? getString(String key) {
    return LocalStorePlatform.getString(key);
  }

  static void remove(String key) {
    LocalStorePlatform.remove(key);
  }
}
