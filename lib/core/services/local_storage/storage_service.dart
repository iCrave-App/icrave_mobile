import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:icrave_mobile/core/services/local_storage/secure_storage_service.dart';
/*
class StorageService {
  final SecureStorageService _secureStorageService = SecureStorageService();

  Future setThemeMode(String themeMode) async {
    await _secureStorageService.setStringValue(
        AppConstants.kThemeMode, themeMode);
  }

  Future<String> getThemeMode() async {
    return await _secureStorageService.getStringValue(AppConstants.kThemeMode);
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
  }

  Future<bool?> getTermsAndConditionTargetSavings() async {
    return await _secureStorageService
        .getBooleanValue('@getTermsAndConditionTargetSavings');
  }

  Future saveTermsAndConditionTargetSavings(bool value) async {
    await _secureStorageService.setBooleanValue(
        '@getTermsAndConditionTargetSavings', value);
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

  Future<String?> getToken() async {
    return await _secureStorageService.getStringValue('@token');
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

  Future savePinSet(String value) async {
    await _secureStorageService.setStringValue('pinStatus', value);
  }

  Future<String?> getPinSet() async {
    return await _secureStorageService.getStringValue('pinStatus');
  }

  Future saveTransactionBiometricEnabled(bool value) async {
    await _secureStorageService.setBooleanValue('transactionBioEnabled', value);
  }

  Future<bool> getTransactionBiometricEnabled() async {
    return await _secureStorageService.getBooleanValue('transactionBioEnabled');
  }

  Future saveBiometricEnabled(bool value) async {
    _secureStorageService.setBooleanValue('bioEnabled', value);
  }

  Future<bool> getBiometricEnabled() async {
    return await _secureStorageService.getBooleanValue('bioEnabled');
  }

  Future saveAcceptedTerms() async {
    _secureStorageService.setBooleanValue('termsAccepted', true);
  }

  Future<bool> getAcceptedTerms() async {
    return await _secureStorageService.getBooleanValue('termsAccepted');
  }

  Future saveBiometricOn(bool val) async {
    _secureStorageService.setBooleanValue('@userHasBiometric', val);
  }

  Future<bool> getBiometricOn() async {
    return await _secureStorageService.getBooleanValue('@userHasBiometric');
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

  Future<void> clearOldData() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.getBool('first_run') ?? true) {
      const storage = FlutterSecureStorage();

      await storage.deleteAll();

      prefs.setBool('first_run', false);
    }
  }



  Future<bool> getHasAcceptedPhoneAndEmailTerms() async {
    return await _secureStorageService
        .getBooleanValue('acceptPhoneAndEmailTerms');
  }

  Future acceptPhoneAndEmailTerms(bool val) async {
    _secureStorageService.setBooleanValue('acceptPhoneAndEmailTerms', val);
  }
}

 */
