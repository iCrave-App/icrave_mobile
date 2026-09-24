import 'dart:io';
import 'package:dio/dio.dart';

abstract class ProfileService {
  updateUserProfile(FormData formData);

  uploadVerificationSelfie(File file);

  deleteUserAccount();
  
  getNotificationSettings();
  
  updateNotificationSettings(Map<String, dynamic> settings);

  updateLocation({required String address, required double latitude, required double longitude});
}
