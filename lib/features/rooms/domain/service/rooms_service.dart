import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

abstract class RoomsService {
  getRooms({int page = 1, int limit = 20, String? categoryId, String? searchTerm});
  getCategories();
  createRoom(dynamic data);
  joinRoom(String roomId);
  getRoomMembers(String roomId);

  // Live Stage Methods
  Future<ApiResponse> startLiveStage(String roomId, String title);
  Future<ApiResponse> endLiveStage(String roomId);
  Future<ApiResponse> joinLiveStage(String roomId);
  Future<ApiResponse> leaveLiveStage(String roomId);
  Future<ApiResponse> raiseHandLiveStage(String roomId);
  Future<ApiResponse> handleHandActionLiveStage(String roomId, String targetUserId, String action);
  Future<ApiResponse> toggleStageMute(String roomId, bool isMuted);
  Future<ApiResponse> getActiveLiveStages();
  Future<ApiResponse> getLiveStageInfo(String roomId);
}
