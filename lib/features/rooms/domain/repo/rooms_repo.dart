abstract class RoomsRepo {
  getRooms({int page = 1, int limit = 20, String? categoryId, String? searchTerm});
  getRoomCategories();
  joinRoom(String roomId);
  createRoom(dynamic data);
  getRoomMembers(String roomId);

  // Live Stage Methods
  startLiveStage(String roomId, String title);
  endLiveStage(String roomId);
  joinLiveStage(String roomId);
  leaveLiveStage(String roomId);
  raiseHandLiveStage(String roomId);
  handleHandActionLiveStage(String roomId, String targetUserId, String action);
  toggleStageMute(String roomId, bool isMuted);
  getActiveLiveStages();
  getLiveStageInfo(String roomId);
}