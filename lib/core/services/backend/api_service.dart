import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/widgets.dart';
import 'package:icrave_mobile/core/constants/api_endpoints.dart';
import 'package:icrave_mobile/core/services/backend/api_error_handler.dart';
import 'package:icrave_mobile/core/services/backend/api_response_model.dart';
import 'package:icrave_mobile/core/services/encryption_service.dart';
import 'package:icrave_mobile/core/services/payload_utils.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
/*
class ApiService {
  final Dio _dio;

  final String? otherBaseUrl;

  ApiService(this._dio, {this.otherBaseUrl}) {
    initializeDio();
  }

  /// This allows you set [header] options outside the backend service class
  void setExtraHeaders(Map<String, dynamic> newHeaders) {
    Map<String, dynamic> existingHeaders = _dio.options.headers;
    newHeaders.forEach((key, value) => existingHeaders.update(key, (_) => value, ifAbsent: () => value));
    _dio.options.headers = existingHeaders;
  }

  void initializeDio() {
    //
    _dio.options = BaseOptions(
      baseUrl: otherBaseUrl ?? Endpoints.baseurl,
      connectTimeout: const Duration(milliseconds: IntConstants.connectionTimeOut),
      receiveTimeout: const Duration(milliseconds: IntConstants.responseTimeOut),
      // set request headers
      headers: {
        "content-Type": "application/json",
      },
    );

    //
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback = (
          X509Certificate cert,
          String host,
          int port,
          ) {
        return true;
      };
      return client;
    };

    _dio.interceptors.add(
      InterceptorsWrapper(
          onRequest: onRequestInterceptors, onResponse: onResponseInterceptors, onError: onErrorInterceptorHandler),
    );
    _dio.interceptors.add(
        PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
        maxWidth: 90));
  }

  Future<void> setToken(RequestOptions option) async {
    String? token = await StorageService().getToken();
    token != null && token != ""
        ? option.headers = {"Authorization": token, "content-type": "application/json"}
        : option.headers = {"content-type": "application/json"};
  }



  onRequestInterceptors(RequestOptions options, RequestInterceptorHandler requestInterceptorHandler) async {
    await setToken(options);

    if (Endpoints.isEncryptionOn) {
      options.data = {
        "encryptedData": EncryptionService.encryptData(options.data),
      };
    }
    else {

      if (options.method.toLowerCase() == 'post' || options.method.toLowerCase() == 'put') {
        options.queryParameters = convertFromNestedPayload(options.data);
      }
    }

    return requestInterceptorHandler.next(options); //continue
  }

  onResponseInterceptors(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (Endpoints.isEncryptionOn) {
      if (response.data is String) {
        if (response.data.toString().isNotEmpty) {
          response.data = json.decode(response.data);
        }
      } else {
        response.data = EncryptionService.decryptResponseToMap(response.data['responseData'] ?? response.data['ResponseData']);
      }
    }

    return handler.next(response);
  }

  onErrorInterceptorHandler(DioException e, handler) {
    return handler.next(e); //continue
  }

  /// This allows you change [baseurl] options outside the backend service class
  void changeBaseUrl(String newBaseUrl) => _dio.options.baseUrl = newBaseUrl;

  apiResponse({dynamic message, dynamic errorCode}) {
    return {
      "message": message ?? "Something went wrong, Please try again later",
      "errorCode": errorCode ?? "000",
    };
  }

  Response? handleError(DioException? e) {
    return ApiErrorHandler().formatToAppropriateErrorResponse(e);
  }

  //
  Dio get dio => _dio;

  // Returns the same instance of dio throughout the application
  ApiService clone() => ApiService(_dio);

  Future<Response<dynamic>> runCall(Future<Response> data) async {
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      return await data;
    } on DioException catch (e) {
      return Future.value(handleError(e));
    }
  }

  Future<Response> uploadFormData(
      String endpoint, {
        required String method,
        dynamic data,
        Map<String, dynamic> customHeaders = const {},
        int? timeout,
      }) async {
    Dio dio = Dio();
    String? token = await StorageService().getToken();
    token != null ? dio.options.headers = {"Authorization": "Bearer $token"} : null;
    // await setHeader();

    if (timeout != null) {
      dio.options.connectTimeout = Duration(milliseconds: timeout);
    }

    // debugPrint((otherBaseUrl ?? Endpoints.baseurl) + endpoint);
    var res = await dio.post(
      (otherBaseUrl ?? Endpoints.baseurl) + endpoint,
      data: data,
    );
    return res;
  }

  Future<ResponseModel<T>> getResponseModel<T>(
      Future<Response> Function() implementationFunction,
      T Function(dynamic data) convertFunction,
      ) async {
    try {
      final response = await implementationFunction();

      final int statusCode = response.statusCode ?? 000;

      if (statusCode >= 200 && statusCode <= 300) {
        return ResponseModel<T>(
          valid: true,
          statusCode: response.statusCode,
          message: response.data["message"],
          data: convertFunction(response.data),
        );
      }

      return ResponseModel<T>(
        valid: false,
        statusCode: response.statusCode,
        message: response.data["message"],
        error: ErrorModel.fromJson(response.data),
      );
    } on DioException catch (e) {
      final errorResult = handleError(e);

      return ResponseModel<T>(
        valid: false,
        statusCode: errorResult?.statusCode ?? 000,
        message: errorResult?.data["message"] ?? 'An error occurred',
        error: ErrorModel.fromJson(errorResult?.data ?? {'error code': "customError", 'message': e.error.toString()}),
      );
    }
  }



}

 */
