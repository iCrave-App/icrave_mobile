abstract class RoomsRepo {
  getRooms();
  joinRoom(String roomId);
  createRoom(String roomId);
  getRoomMembers(String roomId);
}