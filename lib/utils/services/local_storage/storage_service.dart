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
    await _secureStorageService.setStringValue('@token', token);
  }

  Future saveRefreshToken(String token) async {
    await _secureStorageService.setStringValue('@refresh', token);
  }

  Future saveUserOnboardingStatus(bool value) async {
    await _secureStorageService.setBooleanValue('@completedOnboarding', value);



    Future<void> clearOldData() async {
      final prefs = await SharedPreferences.getInstance();

      if (prefs.getBool('first_run') ?? true) {
        const storage = FlutterSecureStorage();

        await storage.deleteAll();

        prefs.setBool('first_run', false);
      }
    }
  }

  Future saveUserPassword(String value) async {
    await _secureStorageService.setStringValue('@password', value);
  }

  Future getUserPassword() async {
    return _secureStorageService.getStringValue('@password');
  }

  Future saveUserPersona(int value) async {
    await _secureStorageService.setIntValue('@userPersona',
        0); // turns it to defualt classic for all users , since there are no longer any other personal that should be on the application for lit app
  }

  Future<int?> getUserPersona() async {
    return await _secureStorageService.getIntValue('@userPersona');
  }



  Future<bool?> getFirstLogin() async {
    return await _secureStorageService.getBooleanValue('@isFirstLogin');
  }

  Future setFirstLogin(bool val) async {
    return await _secureStorageService.setBooleanValue('@isFirstLogin', val);
  }

  Future<String?> getRefreshToken() async {
    return await _secureStorageService.getStringValue('@refresh');
  }


  Future removeToken() async {
    await _secureStorageService.removeValue('@token');
  }


  Future saveBioAuth(bool val) async {
    await _secureStorageService.setBooleanValue('@bioAuth', val);
  }

  Future<bool?> getBioAuth() async {
    return await _secureStorageService.getBooleanValue('@bioAuth');
  }

  Future saveUserId(String value) async {
    await _secureStorageService.setStringValue('userId', value);
  }

  Future<String?> getUserId() async {
    return await _secureStorageService.getStringValue('userId');
  }

  Future savePassword(String value) async {
    await _secureStorageService.setStringValue('password', value);
  }

  Future<String?> getPassword() async {
    return await _secureStorageService.getStringValue('password');
  }

  Future saveBiometricEnabled(bool value) async {
    _secureStorageService.setBooleanValue('bioEnabled', value);
  }

  Future<bool> getBiometricEnabled() async {
    return await _secureStorageService.getBooleanValue('bioEnabled');
  }


  Future saveBiometricOn(bool val) async {
    _secureStorageService.setBooleanValue('@userHasBiometric', val);
  }

  Future<bool> getBiometricOn() async {
    return await _secureStorageService.getBooleanValue('@userHasBiometric');
  }

  Future setColorPalette(int color) async {
    await _secureStorageService.setIntValue(CraveConstants.kColorPalette, color);
  }

  Future<int> getColorPalette() async {
    return await _secureStorageService
        .getIntValue(CraveConstants.kColorPalette) ??
        0;
  }

  Future<String> getUserAccounts() async {
    String val = await _secureStorageService.getStringValue('userAccounts');
    if (val.isEmpty) {
      val = "{}";
    }
    return val;
  }

  Future<void> updateUserAccounts(String accounts) async {
    await _secureStorageService.setStringValue('userAccounts', accounts);
  }

  Future<String?> getToken() async {
    return await _secureStorageService.getStringValue('@token');
  }


}


