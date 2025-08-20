import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' as GETT;
import 'package:icrave_mobile/features/auth/presentation/screens/main_login.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';

class AuthInterceptor extends Interceptor {
  final Dio _refreshDio = Dio(); // Separate Dio instance for refresh requests
  bool _isRefreshing = false;
  final List<Completer<void>> _pendingRequests = [];
  final SecureStorageService _prefs = SecureStorageService();

  Future<void> _refreshToken() async {
    print("Attempting to refresh token...");
    try {
      final response = await _refreshDio.get(
        '${CraveEndpoints.baseUrl}/auth/refresh',
        options: Options(headers: {
          'Authorization': 'Bearer ${CraveConstants.refreshTokenData}',
          'content-type': 'application/json'
        }),
      );

      print("Token refresh successful: ${response.data}");

      await setAuthenticationToken(_prefs, response.data['data']['accessToken'],
          response.data['data']['refreshToken']);

      await setUpTokens(_prefs);
    } catch (e) {
      print("Token refresh failed: $e");
      // Clear tokens and redirect to login on refresh failure
      clearAccessTokenPreferences(_prefs);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        GETT.Get.offAll(const MainLogin());
      });
      throw DioException(
          requestOptions: RequestOptions(path: ''), error: 'Refresh failed');
    }
  }

  Future<void> _queueRequest(RequestOptions options) async {
    print("Queuing request: ${options.path}");
    final completer = Completer<void>();
    _pendingRequests.add(completer);
    await completer.future;
    options.headers['Authorization'] =
        'Bearer ${CraveConstants.accessTokenData}';
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    print("Intercepting request: ${options.method} ${options.path}");

    await setUpTokens(_prefs);

    bool authExpired = isExpired(CraveConstants.accessTokenExpiryData);
    bool refreshExpired = isExpired(CraveConstants.refreshTokenExpiryData);
    bool isLoggedIn = await _prefs.getBooleanValue(CraveConstants.hasLoggedIn);

    print("isLoggedIn ${isLoggedIn}");

    print(
        "Access token expired: $authExpired, Refresh token expired: $refreshExpired");

    if (authExpired && !refreshExpired) {
      if (_isRefreshing) {
        print("Token is already being refreshed, queuing request...");

        await _queueRequest(options);
        return handler.next(options);
      }

      _isRefreshing = true;
      try {
        print("Refreshing token...");

        await _refreshToken();

        options.headers['Authorization'] =
            'Bearer ${CraveConstants.accessTokenData}';

        for (var c in _pendingRequests) {
          c.complete();
        }
        _pendingRequests.clear();
      } finally {
        _isRefreshing = false;
      }
    } else if (authExpired && refreshExpired && isLoggedIn) {
      print("Both tokens expired, redirecting to login...");

      WidgetsBinding.instance.addPostFrameCallback((_) {
        clearAccessTokenPreferences(_prefs);
        GETT.Get.offAll(const MainLogin());
      });

      return handler.reject(DioException(
        requestOptions: options,
        error: 'Both tokens expired',
      ));
    }

    print("Proceeding with request...");
    return handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    print(
        "Response received: ${response.statusCode} ${response.requestOptions.path}");
    if (response.data is String && response.data.toString().isNotEmpty) {
      print("Decoding JSON response...");
      response.data = json.decode(response.data);
    }
    return handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        !isExpired(CraveConstants.refreshTokenExpiryData)) {
      if (!_isRefreshing) {
        _isRefreshing = true;
        try {
          await _refreshToken();
          for (var c in _pendingRequests) {
            c.complete();
          }
          _pendingRequests.clear();
        } finally {
          _isRefreshing = false;
        }
      } else {
        final completer = Completer<void>();
        _pendingRequests.add(completer);
        await completer.future;
      }

      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] =
          'Bearer ${CraveConstants.accessTokenData}';

      try {
        final response = await Dio().fetch(retryOptions);
        return handler.resolve(response);
      } catch (e) {
        return handler.next(err);
      }
    }

    return handler.next(err);
  }


}
