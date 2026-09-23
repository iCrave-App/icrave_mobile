import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _androidOptions = AndroidOptions(
    encryptedSharedPreferences: true,
  );

  static const _firstUnlockOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock,
  );

  final _storage = const FlutterSecureStorage(
    aOptions: _androidOptions,
  );

  // Deletes with default accessibility, then falls back to first_unlock
  // to clean up items stored by a previous version of this service.
  Future<void> _safeWrite(String key, String value) async {
    await _storage.delete(key: key, aOptions: _androidOptions);
    try {
      await _storage.write(key: key, value: value, aOptions: _androidOptions);
    } on PlatformException catch (e) {
      if (e.message?.contains('already exists') == true ||
          e.message?.contains('-25299') == true) {
        await _storage.delete(
          key: key,
          iOptions: _firstUnlockOptions,
          aOptions: _androidOptions,
        );
        await _storage.write(key: key, value: value, aOptions: _androidOptions);
      } else {
        rethrow;
      }
    }
  }

  Future<void> setStringValue(String key, String data) async {
    await _safeWrite(key, data);
  }

  Future<String> getStringValue(String key) async {
    return await _storage.read(key: key, aOptions: _androidOptions) ?? "";
  }

  Future<void> setBooleanValue(String key, bool data) async {
    await _safeWrite(key, data.toString());
  }

  Future<bool> getBooleanValue(String key) async {
    final val = await _storage.read(key: key, aOptions: _androidOptions);
    if (val == null) return false;
    return val.toLowerCase() == "true";
  }

  Future<void> setIntValue(String key, int data) async {
    await _safeWrite(key, data.toString());
  }

  Future<int?> getIntValue(String key) async {
    final val = await _storage.read(key: key, aOptions: _androidOptions) ?? "0";
    return int.tryParse(val) ?? 0;
  }

  Future<void> removeValue(dynamic key) async {
    await _storage.delete(key: key, aOptions: _androidOptions);
  }

  Future<bool> containsKey(key) async {
    return await _storage.containsKey(key: key, aOptions: _androidOptions);
  }
}
