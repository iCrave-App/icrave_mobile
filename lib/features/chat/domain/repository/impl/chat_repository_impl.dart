import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/chat/domain/repository/chat_repository.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';

class ChatRepositoryImpl implements ChatRepository {
  Api api;

  ChatRepositoryImpl({required this.api});

  @override
  fetchRtcToken(String receiverId) async {
    try {
      return await api.dio!.get(CraveEndpoints.userRtcToken,
          queryParameters: {"receiverId": receiverId});
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  fetchRtmToken() async {
    try {
      return await api.dio!.get(
        CraveEndpoints.userRtmToken,
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  notifyDirectMessage(String recipientId, String message) async {
    try {
      return await api.dio!.post(
        CraveEndpoints.notifyDirectMessage,
        data: {
          "recipientId": recipientId,
          "message": message,
        },
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
}
