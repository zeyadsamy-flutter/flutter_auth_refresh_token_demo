import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageHelper {
  static final FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<String?> getSecureData({required String key}) async {
    return await _storage.read(key: key);
  }

  static Future<void> setSecureData({
    required String key,
    required String value,
  }) async {
    await _storage.write(key: key, value: value);
  }

  static Future<void> deleteSecureData({required String key}) async {
    await _storage.delete(key: key);
  }

  static Future<void> deleteAllSecureData() async {
    await _storage.deleteAll();
  }

  static Future<bool> checkContainKey({required String key}) async {
    bool containsKey = await _storage.containsKey(key: key);
    return containsKey;
  }
}
