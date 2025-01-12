import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

class ApiErrorHandler {
  Response? formatToAppropriateErrorResponse(DioException? e) {
    try {
      if (e == null) return null;

      debugPrintErrorDetails(e);

      // Handle specific DioException types
      switch (e.type) {
        case DioExceptionType.cancel:
          return _createResponse('Request was canceled!', e: e);
        case DioExceptionType.connectionTimeout:
          return _createResponse('Connection timed out.', e: e);
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          return _createResponse(
              'Connection timed out!. Try again later',
              e: e);
        case DioExceptionType.connectionError:
          return _createResponse('Please check your network connection!', e: e);
        case DioExceptionType.unknown:
          return _handleUnknownException(e);
        default:
          return _handleGenericError(e);
      }
    } catch (error, stackTrace) {
      debugPrint('[Exception in handleError]: $error\n$stackTrace');
      return _createResponse('An unexpected error occurred!', e: e);
    }
  }

// Helper function to print error details for debugging
  void debugPrintErrorDetails(DioException e) {
    debugPrint('[Error Response]: ${e.response?.data}');
    debugPrint('[Unencrypted Error Response]: ${e.response}');
    debugPrint('[Error Endpoint]: ${e.response?.requestOptions.uri}');
  }

// Helper function to create a standardized response
  Response _createResponse(String message,
      {String? errorCode, DioException? e}) {
    return Response(
      data: _apiResponse(message: message, errorCode: errorCode),
      requestOptions: RequestOptions(path: ''),
      statusCode: e?.response?.statusCode,
      statusMessage: e?.response?.statusMessage,
    );
  }

// Helper function to handle unknown exceptions
  Response _handleUnknownException(DioException e) {
    if (e.error is SocketException || e.error is HttpException) {
      return _createResponse('Please check your network connection!');
    } else if (e.error is FormatException) {
      return _createResponse(
          'Response format error, please try again!, message: ${e.message ?? ''}');
    } else if (e.error is NoSuchMethodError) {
      return _createResponse('An unknown error occurred!');
    } else {
      return _createResponse('An unknown error occurred!');
    }
  }

// Helper function to handle generic errors that don't match specific DioException types
  Response _handleGenericError(DioException e) {
    if (e.response?.data.runtimeType == String &&
        (e.error.toString().contains("404") ||
            e.error.toString().contains("400"))) {
      return _createResponse(
        e.response?.data["description"] ??
            e.response?.data["Description"] ??
            "Oops! Something went wrong. Try again!",
        errorCode: e.error.toString().contains("404") ? '404' : '400',
      );
    } else {
      return _createResponse(
        e.response?.data?.isNotEmpty == true
            ? e.response?.data["description"] ??
                e.response?.data["Description"] ??
                e.response?.data['response']['description']
            : "Oops! Something went wrong. Try again!",
        errorCode: e.response?.data?.isNotEmpty == true
            ? e.response?.data["errorCode"] ?? e.response?.data["ResponseCode"]
            : e.response?.statusCode.toString(),
        e: e,
      );
    }
  }

  Map<String, dynamic> _apiResponse({dynamic message, dynamic errorCode}) {
    return {
      "message": message ?? "Oops! Something went wrong. Try again!",
      "errorCode": errorCode ?? "000",
    };
  }
}
