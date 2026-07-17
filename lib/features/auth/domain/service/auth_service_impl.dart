import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/auth/data/token_data.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo.dart';
import 'package:icrave_mobile/features/auth/domain/service/auth_service.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';

class AuthServiceImpl implements AuthService {
  AuthRepo authRepo;
  SecureStorageService secureStorageService;

  AuthServiceImpl(this.authRepo, this.secureStorageService);

  @override
  Future<ApiResponse> googleAuth(Map<String, dynamic> payload) async {
    Response response = await authRepo.googleAuth(payload);

    return loginSetup(response);
  }

  @override
  Future<ApiResponse> appleAuth(Map<String, dynamic> payload) async {
    Response response = await authRepo.appleAuth(payload);

    return loginSetup(response);
  }

  Future<ApiResponse> loginSetup(Response response) async {
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    ApiResponse apiResponse = ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);

    if (apiResponse.isSuccess) {
      TokenData tokens = TokenData.fromJson(apiResponse.data["tokens"]);

      setAuthenticationToken(
          secureStorageService, tokens.accessToken, tokens.refreshToken);

      secureStorageService.setBooleanValue(CraveConstants.hasLoggedIn, true);
    }
    return apiResponse;
  }

  @override
  Future<ApiResponse> logOut() async {
    Response response = await authRepo.logOut();

    int statusCode = response.statusCode ?? 0;

    clearAccessTokenPreferences(secureStorageService);
    secureStorageService.setBooleanValue(CraveConstants.hasLoggedIn, false);

    // 204 No Content = success with empty body
    final body = response.data;
    if (body == null || body == '' || body is! Map<String, dynamic>) {
      return ApiResponse(statusCode: statusCode, error: false);
    }

    return ApiResponse(
        statusCode: statusCode,
        error: body["error"] ?? false,
        message: body["message"],
        data: body["data"]);
  }

  @override
  Future<ApiResponse> phoneLogin(Map<String, dynamic> payload) async {
    Response response = await authRepo.phoneLogin(payload);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  Future<ApiResponse> refreshToken(Map<String, dynamic> payload) async {
    Response response = await authRepo.refreshToken(payload);

    return loginSetup(response);
  }

  @override
  Future<ApiResponse> resendEmailVerification(
      Map<String, dynamic> payload) async {
    Response response = await authRepo.resendEmailVerification(payload);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  Future<ApiResponse> verifyPhone(Map<String, dynamic> payload) async {
    Response response = await authRepo.verifyPhone(payload);
    return loginSetup(response);
  }

  @override
  Future<ApiResponse> updatePushToken(Map<String, dynamic> payload) async {
    Response response = await authRepo.updatePushToken(payload);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
}
