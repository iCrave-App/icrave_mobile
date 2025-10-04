import 'package:dio/dio.dart';

abstract class ProfileService {
  updateUserProfile(FormData formData);

  deleteUserAccount();
}
