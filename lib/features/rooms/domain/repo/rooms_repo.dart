abstract class RoomsRepo {
  getRooms({int page = 1, int limit = 20, String? categoryId, String? searchTerm});
  getRoomCategories();
  joinRoom(String roomId);
  createRoom(dynamic data);
  getRoomMembers(String roomId);
}