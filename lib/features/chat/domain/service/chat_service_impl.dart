import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/repository/chat_repository.dart';
import 'package:icrave_mobile/features/chat/domain/repository/message_repository.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/internet_connectivity.dart';

class ChatServiceImpl implements ChatService {
  final ChatRepository chatRepository;

  ChatServiceImpl(this.chatRepository);


  @override
  Future<ApiResponse> fetchRtmToken() async {
    dio.Response response = await chatRepository.fetchRtmToken();

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]
    );
  }

  @override
  Future<ApiResponse> fetchRtcToken(String receiverId) async {
    dio.Response response = await chatRepository.fetchRtcToken(receiverId);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]
    );
  }

  @override
  Future<ApiResponse> notifyDirectMessage(String recipientId, String message) async {
    try {
      dio.Response response = await chatRepository.notifyDirectMessage(recipientId, message);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data is Map ? response.data : {};
      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"],
        message: responseBody["message"],
        data: responseBody["data"],
      );
    } catch (e) {
      return ApiResponse(
        statusCode: 500,
        error: e.toString(),
        message: "Failed to send notification: $e",
        data: null,
      );
    }
  }

}
