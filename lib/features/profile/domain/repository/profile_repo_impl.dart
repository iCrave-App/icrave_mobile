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
  deleteUserAccount() async {
    try {
      return await api.dio.delete(
        CraveEndpoints.user,
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  loadUserSettings() async {
    try {
      return await api.dio.get(CraveEndpoints.userSettings);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  resetToDefaults() async {
    try {
      return await api.dio.patch(
          "${CraveEndpoints.userSettings}${CraveEndpoints.resetSettings}");
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  upDateAppSettings(Map<String, dynamic> payload) async {
    try {
      return await api.dio.patch(
          "${CraveEndpoints.userSettings}${CraveEndpoints.appsettings}",
          data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  updateNotificationSettings(Map<String, dynamic> payload) async {
    try {
      return await api.dio.patch(
          "${CraveEndpoints.userSettings}${CraveEndpoints.notificationSettings}",
          data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  updatePrivacySettings(Map<String, dynamic> payload) async {
    try {
      return await api.dio.patch(
          "${CraveEndpoints.userSettings}${CraveEndpoints.privacySettings}",
          data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  updateSearchSettings(Map<String, dynamic> payload) async {
    try {
      return await api.dio.patch(
          "${CraveEndpoints.userSettings}${CraveEndpoints.searchSettings}",
          data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
}
