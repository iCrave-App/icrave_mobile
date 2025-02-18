import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/local_storage/storage_service.dart';

class AuthRepoImpl implements AuthRepo {
  final Api api;
  late SecureStorageService prefs;

  AuthRepoImpl(this.api, this.prefs);


  @override
  setAuthenticationToken(String? authenticationToken, String? refreshToken) {

    if(authenticationToken==null || refreshToken ==null) {
      throw Exception("Auth Token Exception");
    }

    prefs.setStringValue(CraveConstants.accessToken, authenticationToken!);
    prefs.setStringValue(CraveConstants.refreshToken, refreshToken!);


    api.setExtraHeaders({"Authorization": "Bearer $authenticationToken"});

  }

  @override
  googleAuth(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.post(CraveEndpoints.googleAuth, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  logOut(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.post(CraveEndpoints.logout, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  phoneLogin(Map<String, dynamic> payload) async {
    try {
      print("inside phone login");
      return await api.dio!.post(CraveEndpoints.phoneLogin, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  refreshToken(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.get(CraveEndpoints.refreshToken, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  resendEmailVerification(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.post(CraveEndpoints.verifyEmail, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  verifyPhone(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.post(CraveEndpoints.verifyPhone, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
}
