abstract class RoomManagementService {
  Future<List<GroupMember>> getRoomMembers(String roomId);
  Future<void> removeMemberFromRoom(String roomId, String memberId);
  Future<void> makeRoomAdmin(String roomId, String memberId);
  Future<void> leaveRoom(String roomId);
  Future<void> reportRoom(String roomId, String reason);
  Future<bool> isUserAdmin(String roomId, String userId);
}

class GroupMember {
  final String id;
  final String name;
  final String? avatar;
  final bool isOnline;
  final String lastSeen;
  final bool isAdmin;

  GroupMember({
    required this.id,
    required this.name,
    this.avatar,
    required this.isOnline,
    required this.lastSeen,
    this.isAdmin = false,
  });
}