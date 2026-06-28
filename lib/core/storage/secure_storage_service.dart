import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';

class SecureStorageService {
  SecureStorageService._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<void> saveToken(String token) async {
    await _storage.write(key: AppConfig.jwtStorageKey, value: token);
  }

  static Future<String?> getToken() async {
    return _storage.read(key: AppConfig.jwtStorageKey);
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: AppConfig.jwtStorageKey);
  }
}
