import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/profile/domain/repository/profile_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';

class ProfileRepoImpl implements ProfileRepo {
  final Api api;

  ProfileRepoImpl({required this.api});

  @override
  updateUserProfile(formData) async {
    try {
      return await api.dio.patch(
        CraveEndpoints.updateUserProfile,
          data: formData, 
        //  options: Options(contentType: 'multipart/form-data')
          );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  uploadVerificationSelfie(FormData formData) async {
    try {
      return await api.dio.post(
        CraveEndpoints.verifyLiveliness,
        data: formData,
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
  
  @override
  deleteUserAccount() async{
    try {
      return await api.dio.delete(
        CraveEndpoints.user,
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getNotificationSettings() async {
    try {
      return await api.dio.get(
        CraveEndpoints.getNotificationSettings,
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  updateNotificationSettings(Map<String, dynamic> settings) async {
    try {
      return await api.dio.patch(
        CraveEndpoints.updateNotificationSettings,
        data: settings,
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  updateLocation({required String address, required double latitude, required double longitude}) async {
    try {
      return await api.dio.patch(
        CraveEndpoints.updateLocation,
        data: {
          'address': address,
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
        },
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

}
