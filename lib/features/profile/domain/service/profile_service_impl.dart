import 'dart:io';
import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/profile/domain/repository/profile_repo.dart';
import 'package:icrave_mobile/features/profile/domain/service/profile_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

class ProfileServiceImpl implements ProfileService {
  ProfileRepo profileRepo;
  ProfileServiceImpl(this.profileRepo);

  @override
  updateUserProfile(finalFormData) async {
    //FormData formdata = FormData.fromMap(payload);

    Response response = await profileRepo.updateUserProfile(finalFormData);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  uploadVerificationSelfie(File file) async {
    final fileName = file.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(
        file.path,
        filename: fileName,
      ),
    });

    Response response = await profileRepo.uploadVerificationSelfie(formData);

    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
      statusCode: statusCode,
      error: response.data["error"],
      message: response.data["message"],
      data: responseBody["data"],
    );
  }

  @override
  deleteUserAccount() async {
    Response response = await profileRepo.deleteUserAccount();

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data; 

      return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  getNotificationSettings() async {
    Response response = await profileRepo.getNotificationSettings();

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  updateNotificationSettings(Map<String, dynamic> settings) async {
    Response response = await profileRepo.updateNotificationSettings(settings);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  updateLocation({required String address, required double latitude, required double longitude}) async {
    Response response = await profileRepo.updateLocation(
      address: address,
      latitude: latitude,
      longitude: longitude,
    );

    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data is Map<String, dynamic> ? response.data : {};

    return ApiResponse(
      statusCode: statusCode,
      error: response.data != null && response.data is Map ? response.data["error"] : null,
      message: response.data != null && response.data is Map ? response.data["message"] : null,
      data: responseBody["data"],
    );
  }
}
