import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/local_storage/storage_service.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';

class AuthRepoImpl implements AuthRepo {
  final Api api;

  AuthRepoImpl(this.api);

  @override
  googleAuth(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.post(CraveEndpoints.googleAuth, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  appleAuth(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.post(CraveEndpoints.appleAuth, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  logOut(
      // Map<String, dynamic> payload
      ) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.logout,
        //  data: payload
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  phoneLogin(Map<String, dynamic> payload) async {
    try {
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



  @override
  updatePushToken(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.patch(CraveEndpoints.updatePushToken, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
}


// Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiI2ODM2ZjgxODI4NzFjNDg4ZDM5NDI1NzYiLCJlbWFpbCI6ImFwaHJhb2pvbW9AZ21haWwuY29tIiwiaWF0IjoxNzU2NjU5MDgzLCJleHAiOjE3NTY2NjI2ODN9.pnY4hGnKTtpxdehCN2YfJ9XVKkQYBswYfl4-RUJMkOU