import 'package:dio/dio.dart';

abstract class ProfileService {
  updateUserProfile(FormData formData);

  deleteUserAccount();


  loadUserSettings();
  updateNotificationSettings(Map<String, dynamic> payload);
  updatePrivacySettings(Map<String, dynamic> payload);
  updateSearchSettings(Map<String, dynamic> payload);
  upDateAppSettings(Map<String, dynamic> payload);
  resetToDefaults();
}
