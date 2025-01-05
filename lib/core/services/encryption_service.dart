/*
import 'dart:convert';

import 'package:encrypt/encrypt.dart' as e;
import 'package:lit/core/constants/app_environment_config.dart';

class EncryptionService {
  static final _key = e.Key.fromUtf8(EnvironmentalConfig.encryptionKey);
  static final _iv = e.IV.fromLength(16);
  static final _encrypter = e.Encrypter(e.AES(_key, mode: e.AESMode.cbc));

  static String encryptData(dynamic data) {
    final encrypted = _encrypter.encrypt(jsonEncode(data), iv: _iv);
    return encrypted.base64;
  }

  static dynamic decryptData(String data) {
    final encrypted = e.Encrypted.from64(data);
    final decrypted = _encrypter.decrypt(encrypted, iv: _iv);
    return decrypted;
  }

  static decryptResponseToMap(String data) {
    if (data.toLowerCase() == 'null' || data.isEmpty) {
      return {};
    }

    var result = decryptData(data);
    if (result == null || result.toString().isEmpty) {
      return {};
    }
    var mappedResult = json.decode(result);

    return mappedResult;
  }
}

 */


