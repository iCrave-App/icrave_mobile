
import 'package:dio/dio.dart';

abstract class ProfileRepo {

updateUserProfile(FormData formData);

deleteUserAccount();

getNotificationSettings();

updateNotificationSettings(Map<String, dynamic> settings);

}
