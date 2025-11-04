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
  loadUserSettings() async {
    Response response = await profileRepo.loadUserSettings();
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  resetToDefaults() async {
    Response response = await profileRepo.resetToDefaults();
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = -response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  upDateAppSettings(Map<String, dynamic> payload) async {
    Response response = await profileRepo.upDateAppSettings(payload);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = -response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  updateNotificationSettings(Map<String, dynamic> payload) async {
    Response response = await profileRepo.updateNotificationSettings(payload);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = -response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  updatePrivacySettings(Map<String, dynamic> payload) async {
    Response response = await profileRepo.updatePrivacySettings(payload);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = -response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  updateSearchSettings(Map<String, dynamic> payload) async {
    Response response = await profileRepo.updateSearchSettings(payload);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = -response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
}
