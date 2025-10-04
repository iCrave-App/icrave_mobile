import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/notifications/domain/repository/notifications_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';

import '../../../../utils/services/backend/api.dart';

class NotificationsRepoImpl implements NotificationsRepo {
  final Api api;
  NotificationsRepoImpl({
    required this.api,
  });

  @override
  getNotifications(Map<String, dynamic> queryParams) async {
    try {
      return await api.dio
          .get(CraveEndpoints.notifications, queryParameters: queryParams);
    } on DioException catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getUnReadCount() async {
    try {
      return await api.dio.get(
          "${CraveEndpoints.notifications}/${CraveEndpoints.notificationsCount}");
    } on DioException catch (e) {
      return api.handleError(e);
    }
  }

  @override
  markAllAsRead() async{

 try {
      return await api.dio.patch(
          "${CraveEndpoints.notifications}/${CraveEndpoints.markAllasRead}");
    } on DioException catch (e) {
      return api.handleError(e);
    }
  }

  @override
  markOneAsRead(String id) async {
 try {
      return await api.dio.patch(
          "${CraveEndpoints.notifications}/$id");
    } on DioException catch (e) {
      return api.handleError(e);
    }
  }
}
