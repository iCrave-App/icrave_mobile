import 'package:dio/dio.dart';

abstract class ProfileService {
  updateUserProfile(FormData formData);
  verifyLiveliness(FormData formData);
  uploadVoiceBio(FormData formData);

  deleteUserAccount();
  
  getNotificationSettings();
  
  updateNotificationSettings(Map<String, dynamic> settings);
}
