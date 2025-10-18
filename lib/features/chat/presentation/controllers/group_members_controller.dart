import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/chat_controlller.dart';
import 'package:icrave_mobile/features/rooms/domain/service/room_management_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class GroupMembersController extends GetxController {
  final String groupId;
  
  final RxList<GroupMember> members = <GroupMember>[].obs;
  final RxBool isLoading = true.obs;
  late final AgoraChatService _agora;

  GroupMembersController({required this.groupId});

  @override
  void onInit() {
    super.onInit();
    _agora = Get.find<AgoraChatService>();
    loadMembers();
  }

  Future<void> loadMembers() async {
    try {
      isLoading.value = true;
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Mock data to avoid Agora SDK error
      final mockMembers = [
        GroupMember(
          id: '1',
          name: 'Room Admin',
          avatar: '',
          isOnline: true,
          lastSeen: '',
          isAdmin: true,
        ),
        GroupMember(
          id: '2',
          name: 'User 1',
          avatar: '',
          isOnline: false,
          lastSeen: '2 hours ago',
        ),
        GroupMember(
          id: '3',
          name: 'User 2',
          avatar: '',
          isOnline: true,
          lastSeen: '',
        ),
      ];
      
      members.assignAll(mockMembers);
    } catch (e) {
      print('Error loading members: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeMember(String memberId) async {
    try {
      showLoading();
      await AgoraChatService.client.chatRoomManager
          .removeChatRoomMembers(groupId, [memberId]);
      members.removeWhere((member) => member.id == memberId);
      
      Get.back(); // Close loading dialog
      showSuccess('Member removed successfully');
    } catch (e) {
      Get.back();
      showError('Failed to remove member: $e');
    }
  }

  Future<void> makeAdmin(String memberId) async {
    try {
      showLoading();
      await AgoraChatService.client.chatRoomManager
          .addChatRoomAdmin(groupId, memberId);
      final memberIndex = members.indexWhere((member) => member.id == memberId);
      if (memberIndex != -1) {
        final updatedMember = GroupMember(
          id: members[memberIndex].id,
          name: members[memberIndex].name,
          avatar: members[memberIndex].avatar,
          isOnline: members[memberIndex].isOnline,
          lastSeen: members[memberIndex].lastSeen,
          isAdmin: true,
        );
        members[memberIndex] = updatedMember;
      }
      Get.back(); // Close loading dialog
      showSuccess('Member promoted to admin');
    } catch (e) {
      Get.back();
      showError('Failed to make admin: $e');
    }
  }

  Future<void> refreshMembers() async {
    await loadMembers();
  }

  String? _sanitizeUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http://')) {
      return url.replaceFirst('http://', 'https://');
    }
    return url;
  }
}
