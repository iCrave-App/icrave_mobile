import 'package:icrave_mobile/features/rooms/data/chat_room_members_response.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/domain/repo/rooms_repo.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

class RoomsServiceImpl extends RoomsService {
  final RoomsRepo roomsRepo;

  RoomsServiceImpl(this.roomsRepo);

  @override
  Future<ApiResponse<ChatRoomsResponse>> getRooms({int page = 1, int limit = 20, String? categoryId, String? searchTerm}) async {
    try {
      var response = await roomsRepo.getRooms(page: page, limit: limit, categoryId: categoryId, searchTerm: searchTerm);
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
  Future<ApiResponse> getCategories() async {
    try {
      var response = await roomsRepo.getRoomCategories();
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;

      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e, stack) {
      print("❌ ERROR OCCURRED DURING getCategories: $e");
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
  Future<ApiResponse> createRoom(dynamic data) async {
    try {
      var response = await roomsRepo.createRoom(data);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;

      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e, stack) {
      print("❌ ERROR OCCURRED DURING createRoom: $e");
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

  // ================= Live Stage Implementations =================

  @override
  Future<ApiResponse> startLiveStage(String roomId, String title) async {
    try {
      var response = await roomsRepo.startLiveStage(roomId, title);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;
      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e) {
      return ApiResponse(statusCode: 500, error: true, message: "$e", data: null);
    }
  }

  @override
  Future<ApiResponse> endLiveStage(String roomId) async {
    try {
      var response = await roomsRepo.endLiveStage(roomId);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;
      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e) {
      return ApiResponse(statusCode: 500, error: true, message: "$e", data: null);
    }
  }

  @override
  Future<ApiResponse> joinLiveStage(String roomId) async {
    try {
      var response = await roomsRepo.joinLiveStage(roomId);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;
      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e) {
      return ApiResponse(statusCode: 500, error: true, message: "$e", data: null);
    }
  }

  @override
  Future<ApiResponse> leaveLiveStage(String roomId) async {
    try {
      var response = await roomsRepo.leaveLiveStage(roomId);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;
      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e) {
      return ApiResponse(statusCode: 500, error: true, message: "$e", data: null);
    }
  }

  @override
  Future<ApiResponse> raiseHandLiveStage(String roomId) async {
    try {
      var response = await roomsRepo.raiseHandLiveStage(roomId);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;
      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e) {
      return ApiResponse(statusCode: 500, error: true, message: "$e", data: null);
    }
  }

  @override
  Future<ApiResponse> handleHandActionLiveStage(String roomId, String targetUserId, String action) async {
    try {
      var response = await roomsRepo.handleHandActionLiveStage(roomId, targetUserId, action);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;
      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e) {
      return ApiResponse(statusCode: 500, error: true, message: "$e", data: null);
    }
  }

  @override
  Future<ApiResponse> toggleStageMute(String roomId, bool isMuted) async {
    try {
      var response = await roomsRepo.toggleStageMute(roomId, isMuted);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;
      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e) {
      return ApiResponse(statusCode: 500, error: true, message: "$e", data: null);
    }
  }

  @override
  Future<ApiResponse> getActiveLiveStages() async {
    try {
      var response = await roomsRepo.getActiveLiveStages();
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;
      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e) {
      return ApiResponse(statusCode: 500, error: true, message: "$e", data: null);
    }
  }

  @override
  Future<ApiResponse> getLiveStageInfo(String roomId) async {
    try {
      var response = await roomsRepo.getLiveStageInfo(roomId);
      int statusCode = response.statusCode ?? 0;
      Map<String, dynamic> responseBody = response.data;
      return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"] ?? " ",
        data: responseBody["data"],
      );
    } catch (e) {
      return ApiResponse(statusCode: 500, error: true, message: "$e", data: null);
    }
  }
}
