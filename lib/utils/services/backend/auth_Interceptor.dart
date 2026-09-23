import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' as GETT;
import 'package:icrave_mobile/features/auth/presentation/screens/main_login.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';
import 'package:icrave_mobile/utils/utilities/string_utils.dart';

class AuthInterceptor extends Interceptor {
  final Dio _refreshDio = Dio(); // Separate Dio instance for refresh requests
  bool _isRefreshing = false;
  final List<Completer<void>> _pendingRequests = [];
  final SecureStorageService _prefs = SecureStorageService();

  Future<bool> _refreshToken() async {
    print("Attempting to refresh token...");
    try {
      if (CraveConstants.refreshTokenData.isEmpty) {
        print("Refresh token missing, forcing logout.");
        clearAccessTokenPreferences(_prefs);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          GETT.Get.offAll(const MainLogin());
        });
        return false;
      }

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
      return true;
    } catch (e) {
      print("Token refresh failed: $e");
      // Clear tokens and redirect to login on refresh failure
      clearAccessTokenPreferences(_prefs);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        GETT.Get.offAll(const MainLogin());
      });
      return false;
    }
  }

  // Future<void> _queueRequest(RequestOptions options) async {
  //   print("Queuing request: ${options.path}");
  //   final completer = Completer<void>();
  //   _pendingRequests.add(completer);
  //   try {
  //     await completer.future;
  //     options.headers['Authorization'] =
  //         'Bearer ${CraveConstants.accessTokenData}';
  //   } catch (e) {
  //     completer.completeError(e);
  //   }
  // }

  Future<void> _queueRequest(RequestOptions options) async {
    print("Queuing request: ${options.path}");
    final completer = Completer<void>();
    _pendingRequests.add(completer);
    try {
      await completer.future;
    } catch (e) {
      throw DioException(
        requestOptions: options,
        error: 'Token refresh failed',
        message: 'Failed to refresh authentication token',
        type: DioExceptionType.unknown,
      );
    }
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

        try {
          await _queueRequest(options);
          options.headers['Authorization'] =
              'Bearer ${CraveConstants.accessTokenData}';
          return handler.next(options);
        } catch (e) {
          return handler.reject(
            e is DioException
                ? e
                : DioException(
                    requestOptions: options,
                    error: 'Authentication failed',
                    message: 'Failed to refresh token',
                    type: DioExceptionType.unknown,
                  ),
          );
        }
      }

      _isRefreshing = true;
      try {
        print("Refreshing token...");

        final refreshed = await _refreshToken();
        if (!refreshed) {
          final completersToComplete =
              List<Completer<void>>.from(_pendingRequests);
          _pendingRequests.clear();
          for (var c in completersToComplete) {
            if (!c.isCompleted) {
              c.completeError('refresh_failed');
            }
          }
          return handler.reject(DioException(
            requestOptions: options,
            error: 'Authentication failed',
            message: 'Failed to refresh token',
            type: DioExceptionType.unknown,
          ));
        }

        options.headers['Authorization'] =
            'Bearer ${CraveConstants.accessTokenData}';

        // for (var c in _pendingRequests) {
        //   c.complete();
        // }
        // _pendingRequests.clear();

        final completersToComplete =
            List<Completer<void>>.from(_pendingRequests);
        _pendingRequests.clear();

        for (var c in completersToComplete) {
          if (!c.isCompleted) {
            c.complete();
          }
        }
      } catch (e) {
        print("Failed to refresh token in onRequest: $e");

        // for (var c in _pendingRequests) {
        //   c.completeError(e);
        // }
        // _pendingRequests.clear();

        final completersToComplete =
            List<Completer<void>>.from(_pendingRequests);
        _pendingRequests.clear();

        for (var c in completersToComplete) {
          if (!c.isCompleted) {
            c.completeError(e);
          }
        }

        return handler.reject(
          e is DioException
              ? e
              : DioException(
                  requestOptions: options,
                  error: 'Authentication failed',
                  message: 'Failed to refresh token',
                  type: DioExceptionType.unknown,
                ),
        );
      } finally {
        _isRefreshing = false;
      }
    } else if (authExpired && refreshExpired && isLoggedIn) {
      print("Both tokens expired, clearing session and proceeding unauthenticated...");

      // Clear tokens immediately so subsequent requests don't re-enter this branch
      clearAccessTokenPreferences(_prefs);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        GETT.Get.offAll(() => MainLogin());
      });

      // Proceed without auth instead of rejecting.
      // Public endpoints (phone login, OTP, subscription plans) work fine unauthenticated.
      // Protected endpoints will receive a 401 from the server, handled in onError.
      options.headers.remove('Authorization');
      return handler.next(options);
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
      // response.data = json.decode(response.data);
      try {
        response.data = json.decode(response.data);
      } catch (e) {
        print("Failed to decode JSON response: $e");
      }
    }
    return handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    print("Error intercepted: ${err.response?.statusCode} - ${err.message}");
    if (err.response?.statusCode == 401 &&
        !isExpired(CraveConstants.refreshTokenExpiryData)) {
      if (!_isRefreshing) {
        _isRefreshing = true;
        try {
          print("Attempting token refresh due to 401 error...");
          final refreshed = await _refreshToken();
          if (!refreshed) {
            return handler.next(err);
          }
          // for (var c in _pendingRequests) {
          //   c.complete();
          // }
          // _pendingRequests.clear();
          final completersToComplete =
              List<Completer<void>>.from(_pendingRequests);
          _pendingRequests.clear();

          for (var c in completersToComplete) {
            if (!c.isCompleted) {
              c.complete();
            }
          }
        } catch (refreshError) {
          print("Token refresh failed in onError: $refreshError");

          // for (var c in _pendingRequests) {
          //   c.completeError(refreshError);
          // }
          // _pendingRequests.clear();
          final completersToComplete =
              List<Completer<void>>.from(_pendingRequests);
          _pendingRequests.clear();

          for (var c in completersToComplete) {
            if (!c.isCompleted) {
              c.completeError(refreshError);
            }
          }

          return handler.next(err);
        } finally {
          _isRefreshing = false;
        }
      } else {
        print("Waiting for ongoing token refresh...");
        await _queueRequest(err.requestOptions);
        // final completer = Completer<void>();
        // _pendingRequests.add(completer);
        // try {
        //   await completer.future;
        // } catch (e) {
        //   print("Token refresh failed while waiting: $e");
        //   return handler.next(err);
        // }
      }

      final retryOptions = err.requestOptions.copyWith();
      retryOptions.headers['Authorization'] =
          'Bearer ${CraveConstants.accessTokenData}';

      try {
        print("Retrying original request with new token...");
        final response = await Dio().fetch(retryOptions);
        return handler.resolve(response);
      } catch (e) {
        print("Retry request failed: $e");
        return handler.next(err);
      }
    }

    return handler.next(err);
  }
}
