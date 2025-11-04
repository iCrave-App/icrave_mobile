import 'package:dio/dio.dart';
import 'package:dio/src/form_data.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/domain/repo/rooms_repo.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

class RoomsServiceImpl extends RoomsService {
  final RoomsRepo roomsRepo;

  RoomsServiceImpl(this.roomsRepo);

  @override
  Future<ApiResponse<ChatRoomsResponse>> getRooms(
      Map<String, dynamic> queryParams) async {
    try {
      var response = await roomsRepo.getRooms(queryParams);
      //   print("📦 userDetails RESPONSE: ${response.data}");
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;

      ChatRoomsResponse chatRoomsResponse = ChatRoomsResponse.fromJson(
        responseBody,
      );

      return ApiResponse<ChatRoomsResponse>(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: chatRoomsResponse,
      );
    } catch (e, stack) {
      print("❌ ERROR OCCURRED DURING getRoom: $e");
      print("📍 STACK TRACE: $stack");
      return ApiResponse(
        statusCode: 500,
        error: true,
        message: "Something went wrong",
        data: null,
      );
    }
  }

  @override
  Future<ApiResponse> joinRoom(String roomId) async {
    try {
      var response = await roomsRepo.joinRoom(roomId);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;

      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody,
      );
    } catch (e, stack) {
      print("❌ ERROR OCCURRED DURING Joining room: $e");
      print("📍 STACK TRACE: $stack");
      return ApiResponse(
        statusCode: 500,
        error: true,
        message: "Something went wrong",
        data: null,
      );
    }
  }

  @override
  createRoom(FormData payload) async {
    Response response = await roomsRepo.createRoom(payload);
    int statusCode = response.statusCode ?? 0;
    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data['error'],
        message: response.data['message'],
        data: responseBody['data']);
  }

  @override
  getChatInfo(String roomId) async {
    Response response = await roomsRepo.getChatInfo(roomId);
    int statusCode = response.statusCode ?? 0;
    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data['error'],
        message: response.data['message'],
        data: responseBody['data']);
  }

  @override
  getChatMemebers(String roomId, Map<String, dynamic> queryParams) async {
    Response response = await roomsRepo.getChatMemebers(roomId, queryParams);
    int statusCode = response.statusCode ?? 0;
    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data['error'],
        message: response.data['message'],
        data: responseBody['data']);
  }

  @override
  getchatroomCategories() async {
    Response response = await roomsRepo.getchatroomCategories();
    int statusCode = response.statusCode ?? 0;
    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data['error'],
        message: response.data['message'],
        data: responseBody['data']);
  }

  @override
  leaveChatRoom(String roomId) async {
    Response response = await roomsRepo.leaveChatRoom(roomId);
    int statusCode = response.statusCode ?? 0;
    Map<String, dynamic> responseBody = response.data;

    return ApiResponse( 
      statusCode: statusCode, 
      error: response.data['error'], 
      message: response.data['message'], 
      data: responseBody['data']
    );
  }
}
