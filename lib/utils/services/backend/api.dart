import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/widgets.dart';
import 'package:icrave_mobile/features/auth/presentation/screens/main_login.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api_error_handler.dart';
import 'package:icrave_mobile/utils/services/backend/auth_Interceptor.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/local_storage/storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/payload_utils.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class Api {
  final Dio _dio;

  Api(this._dio) {
    initializeDio();
  }

  Dio get dio => _dio;

  Api clone() => Api(_dio);

  void setExtraHeaders(Map<String, dynamic> newHeaders) {
    Map<String, dynamic> existingHeaders = _dio.options.headers;
    newHeaders.forEach((key, value) =>
        existingHeaders.update(key, (_) => value, ifAbsent: () => value));
    _dio.options.headers = existingHeaders;
  }

  void initializeDio() {
    _dio.options = BaseOptions(
      baseUrl: CraveEndpoints.baseUrl,
      connectTimeout:
          const Duration(milliseconds: CraveConstants.connectionTimeOut),
      receiveTimeout:
          const Duration(milliseconds: CraveConstants.responseTimeOut),
      /*
      headers: {
        "content-Type": "application/json",
      },

       */
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
          onRequest: onRequestInterceptors,
          onResponse: onResponseInterceptors,
          onError: onErrorInterceptorHandler),
    );
   _dio.interceptors.add(AuthInterceptor());
    _dio.interceptors.add(PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
        maxWidth: 90));
  }

  Future<void> setAuthToken(RequestOptions option) async {

    String? token = await StorageService().getToken();

    print("TOKEN FROM SETAUTHTOKEN  $token");

    token != null && token != ""
        ? option.headers = {
            "Authorization": "Bearer $token",
            "content-type": "application/json"
          }
        : option.headers = {"content-type": "application/json"};
  }

  onRequestInterceptors(RequestOptions options,
      RequestInterceptorHandler requestInterceptorHandler) async {
    await setAuthToken(options);

    print("ENDPOINT ${options.baseUrl}");
    return requestInterceptorHandler.next(options); //continue
  }

  onResponseInterceptors(
      Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (response.data is String) {
      print("status code ${response.statusCode}");
      if (response.data.toString().isNotEmpty) {
        response.data = json.decode(response.data);
      }
    }

    return handler.next(response);
  }

  onErrorInterceptorHandler(DioException e, handler) {
    print("EXCEPTION EEE ${e.error}");
    return handler.next(e);
  }

  void changeBaseUrl(String newBaseUrl) => _dio.options.baseUrl = newBaseUrl;

  apiResponse({dynamic message, dynamic errorCode}) {
    return {
      "message": message ?? "Oops! Something went wrong. Try again!",
      "errorCode": errorCode ?? "000",
    };
  }

  Response? handleError(DioException? e) {
    return ApiErrorHandler().formatToAppropriateErrorResponse(e);
  }

  Future<Response<dynamic>> runCall(Future<Response> data) async {
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      return await data;
    } on DioException catch (e) {
      return Future.value(handleError(e));
    }
  }
}
