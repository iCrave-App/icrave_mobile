import 'package:icrave_mobile/features/rooms/data/chat_room_members_response.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/domain/repo/rooms_repo.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

class RoomsServiceImpl extends RoomsService {
  final RoomsRepo roomsRepo;

  RoomsServiceImpl(this.roomsRepo);

  @override
  Future<ApiResponse<ChatRoomsResponse>> getRooms() async {
    try {
      var response = await roomsRepo.getRooms();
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
  Future<ApiResponse<ChatRoomMembersResponse>> getRoomMembers(String roomId) async {
    try {
      var response = await roomsRepo.getRoomMembers(roomId);

      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;
      print("📦 GET ROOM MEMBERS RESPONSE: ${response.data}");
      // ChatRoomsResponse chatRoomsResponse = ChatRoomsResponse.fromJson(
      //   responseBody,
      // );

      ChatRoomMembersResponse chatRoomMemeberResponse =
          ChatRoomMembersResponse.fromJson(responseBody);

      return ApiResponse<ChatRoomMembersResponse>(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: chatRoomMemeberResponse,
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
}
