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
          return _createResponse('Connection timed out!. Try again later',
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
    } else if (e.message != null && e.message!.isNotEmpty) {
      return _createResponse(e.message!);
    } else {
      return _createResponse('Something went wrong. Please try again.');
    }
  }

// Helper function to handle generic errors that don't match specific DioException types
  Response _handleGenericError(DioException e) {
    final data = e.response?.data;
    final status = e.response?.statusCode;

    // If backend returns plain text or HTML, avoid Map indexing.
    if (data is String) {
      return _createResponse(
        data.isNotEmpty ? data : "Oops! Something went wrong. Try again!",
        errorCode: status?.toString(),
        e: e,
      );
    }

    if (data is Map) {
      final rawMessage = data["message"] ??
          data["Message"] ??
          data["error"] ??
          data["response"]?["description"] ??
          "Oops! Something went wrong. Try again!";
      final message = _normalizeMessage(rawMessage);

      final errorCode =
          data["errorCode"] ?? data["ResponseCode"] ?? status?.toString();

      return _createResponse(message, errorCode: errorCode, e: e);
    }

    return _createResponse(
      "Oops! Something went wrong. Try again!",
      errorCode: status?.toString(),
      e: e,
    );
  }

  String _normalizeMessage(dynamic message) {
    if (message is Iterable) {
      final messages = message
          .map((item) => item.toString().trim())
          .where((item) => item.isNotEmpty)
          .toList();
      return messages.isEmpty
          ? "Oops! Something went wrong. Try again!"
          : messages.join('\n');
    }

    if (message is Map) {
      return message.values.map((value) => value.toString()).join('\n');
    }

    final normalized = message?.toString().trim() ?? '';
    return normalized.isEmpty
        ? "Oops! Something went wrong. Try again!"
        : normalized;
  }

  Map<String, dynamic> _apiResponse({dynamic message, dynamic errorCode}) {
    return {
      "message": message ?? "Oops! Something went wrong. Try again!",
      "errorCode": errorCode ?? "000",
    };
  }
}
