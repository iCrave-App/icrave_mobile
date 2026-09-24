import 'package:dio/dio.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

abstract class FlashCravingsService {
  Future<ApiResponse> postCraving({
    required String cravingText,
    String? category,
    String? locationName,
    double? latitude,
    double? longitude,
  });

  Future<ApiResponse> getFeed({
    int page = 1,
    int limit = 30,
    String? category,
    double? latitude,
    double? longitude,
  });

  Future<ApiResponse> getMyCravings();

  Future<ApiResponse> respondToCraving(String cravingId, {String? message});

  Future<ApiResponse> deleteCraving(String cravingId);
}

class FlashCravingsServiceImpl extends FlashCravingsService {
  final Api api;

  FlashCravingsServiceImpl(this.api);

  @override
  Future<ApiResponse> postCraving({
    required String cravingText,
    String? category,
    String? locationName,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final response = await api.dio!.post(
        CraveEndpoints.flashCravings,
        data: {
          'cravingText': cravingText,
          if (category != null) 'category': category,
          if (locationName != null) 'locationName': locationName,
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
        },
      );
      final responseBody = response.data;
      return ApiResponse(
        statusCode: response.statusCode ?? 200,
        error: responseBody['error'] ?? false,
        message: responseBody['message'] ?? 'Craving posted successfully!',
        data: responseBody['data'],
      );
    } catch (e) {
      if (e is DioException) {
        final res = api.handleError(e);
        return ApiResponse(statusCode: res?.statusCode ?? 500, error: true, message: res?.data?['message'] ?? '$e');
      }
      return ApiResponse(statusCode: 500, error: true, message: '$e');
    }
  }

  @override
  Future<ApiResponse> getFeed({
    int page = 1,
    int limit = 30,
    String? category,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final url = CraveEndpoints.getFlashCravingsFeed(
        page: page,
        limit: limit,
        category: category,
        latitude: latitude,
        longitude: longitude,
      );
      final response = await api.dio!.get(url);
      final responseBody = response.data;
      return ApiResponse(
        statusCode: response.statusCode ?? 200,
        error: responseBody['error'] ?? false,
        message: responseBody['message'] ?? '',
        data: responseBody['data'],
      );
    } catch (e) {
      if (e is DioException) {
        final res = api.handleError(e);
        return ApiResponse(statusCode: res?.statusCode ?? 500, error: true, message: res?.data?['message'] ?? '$e');
      }
      return ApiResponse(statusCode: 500, error: true, message: '$e');
    }
  }

  @override
  Future<ApiResponse> getMyCravings() async {
    try {
      final response = await api.dio!.get(CraveEndpoints.myFlashCravings);
      final responseBody = response.data;
      return ApiResponse(
        statusCode: response.statusCode ?? 200,
        error: responseBody['error'] ?? false,
        message: responseBody['message'] ?? '',
        data: responseBody['data'],
      );
    } catch (e) {
      if (e is DioException) {
        final res = api.handleError(e);
        return ApiResponse(statusCode: res?.statusCode ?? 500, error: true, message: res?.data?['message'] ?? '$e');
      }
      return ApiResponse(statusCode: 500, error: true, message: '$e');
    }
  }

  @override
  Future<ApiResponse> respondToCraving(String cravingId, {String? message}) async {
    try {
      final response = await api.dio!.post(
        CraveEndpoints.respondFlashCraving(cravingId),
        data: {'message': message ?? 'I Crave This Too! 🔥'},
      );
      final responseBody = response.data;
      return ApiResponse(
        statusCode: response.statusCode ?? 200,
        error: responseBody['error'] ?? false,
        message: responseBody['message'] ?? 'Responded successfully!',
        data: responseBody['data'],
      );
    } catch (e) {
      if (e is DioException) {
        final res = api.handleError(e);
        return ApiResponse(statusCode: res?.statusCode ?? 500, error: true, message: res?.data?['message'] ?? '$e');
      }
      return ApiResponse(statusCode: 500, error: true, message: '$e');
    }
  }

  @override
  Future<ApiResponse> deleteCraving(String cravingId) async {
    try {
      final response = await api.dio!.delete(CraveEndpoints.deleteFlashCraving(cravingId));
      final responseBody = response.data;
      return ApiResponse(
        statusCode: response.statusCode ?? 200,
        error: responseBody['error'] ?? false,
        message: responseBody['message'] ?? 'Craving deleted',
        data: responseBody['data'],
      );
    } catch (e) {
      if (e is DioException) {
        final res = api.handleError(e);
        return ApiResponse(statusCode: res?.statusCode ?? 500, error: true, message: res?.data?['message'] ?? '$e');
      }
      return ApiResponse(statusCode: 500, error: true, message: '$e');
    }
  }
}
