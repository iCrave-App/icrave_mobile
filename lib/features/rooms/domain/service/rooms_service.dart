abstract class RoomsService {
  getRooms({int page = 1, int limit = 20, String? categoryId, String? searchTerm});
  getCategories();
  createRoom(dynamic data);
  joinRoom(String roomId);
  getRoomMembers(String roomId);
}
