
import 'package:dio/dio.dart';

abstract class ProfileRepo {

updateUserProfile(FormData formData);

uploadVerificationSelfie(FormData formData);

deleteUserAccount();

getNotificationSettings();

updateNotificationSettings(Map<String, dynamic> settings);

updateLocation({required String address, required double latitude, required double longitude});
}
