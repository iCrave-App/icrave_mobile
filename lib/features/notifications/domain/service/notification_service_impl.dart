import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/notifications/domain/repository/notifications_repo.dart';
import 'package:icrave_mobile/features/notifications/domain/service/notification_service.dart';

import '../../../../utils/services/backend/api_response_model.dart';

class NotificationServiceImpl implements NotificationService {
  NotificationsRepo notificationsRepo;

  NotificationServiceImpl(this.notificationsRepo);

  @override
  getNotifications(Map<String, dynamic> queryParams) async {
    Response response = await notificationsRepo.getNotifications(queryParams);
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  getUnReadCount() async {
    Response response = await notificationsRepo.getUnReadCount();

    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  markAllAsRead() async {
    Response response = await notificationsRepo.markAllAsRead();
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  markOneAsRead(String id) async {
    Response response = await notificationsRepo.markOneAsRead(id);

    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
}
