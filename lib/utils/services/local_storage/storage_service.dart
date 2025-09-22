import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService
{

  final SecureStorageService _secureStorageService = SecureStorageService();

  Future setThemeMode(String themeMode) async {
    await _secureStorageService.setStringValue(
        CraveConstants.kThemeMode, themeMode);
  }

  Future<String> getThemeMode() async {
    return await _secureStorageService.getStringValue(
        CraveConstants.kThemeMode);
  }


  Future saveStringToStorage(
      {required String key, required String value}) async {
    await _secureStorageService.setStringValue(key, value);
  }

  Future<String> getStringFromStorage({required String key}) async {
    return _secureStorageService.getStringValue(key);
  }

  Future saveToken(String token) async {
    await _secureStorageService.setStringValue(CraveConstants.accessToken, token);
  }

  Future saveRefreshToken(String token) async {
    await _secureStorageService.setStringValue(CraveConstants.refreshToken, token);
  }



  Future<String?> getRefreshToken() async {
    return await _secureStorageService.getStringValue(CraveConstants.refreshToken);
  }


  Future removeToken() async {
    await _secureStorageService.removeValue(CraveConstants.accessToken);
  }

  Future<String?> getUserId() async {
    return await _secureStorageService.getStringValue('userId');
  }


  Future setColorPalette(int color) async {
    await _secureStorageService.setIntValue(CraveConstants.kColorPalette, color);
  }

  Future<int> getColorPalette() async {
    return await _secureStorageService
        .getIntValue(CraveConstants.kColorPalette) ??
        0;
  }

  Future<String> getUser() async {
    String val = await _secureStorageService.getStringValue('user');
    if (val.isEmpty) {
      val = "{}";
    }
    return val;
  }


  Future<String?> getToken() async {
    return await _secureStorageService.getStringValue(CraveConstants.accessToken);
  }


}


