import 'package:get/get.dart';
import 'package:icrave_mobile/features/rooms/data/chat_room_members_response.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class RoomsController extends GetxController {
  final RoomsService _apiService = Get.find<RoomsService>();
  var chatRoomRes = Rxn<ChatRoomsResponse>();
  RxList<ChatRoom> chatRooms = <ChatRoom>[].obs;
  final RxBool isJoiningRoom = false.obs;
  final RxBool isLoading = true.obs;
  late ChatRoomMembersResponse chatRoomsMembersResponse;

  final RxList<ChatRoomMember> roomMembers = <ChatRoomMember>[].obs;

  @override
  void onInit() {
    super.onInit();
    print("loaddinggg rooms for you");
    print("loaddinggg rooms for you");
    print("loaddinggg rooms for you");
    _initializeRooms();
  }

  Future<void> _initializeRooms() async {
    await getRooms();
  }

  Future<void> getRooms() async {
    try {
      isLoading.value = true;
      ApiResponse response = await _apiService.getRooms();
      if (response.isSuccess) {
        print("printing response");
        print("Rooms response: ${response.data.toString()}");
        print(response.data.toString());
        chatRoomRes.value = response.data;
        chatRooms.assignAll(chatRoomRes.value!.data.data);
      } else {
        showError(response.message ?? "User Detail Retrival failed");
      }
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> joinRoom(String roomId) async {
    //   if (isJoiningRoom.value) {
    //   print("⚠️ Already joining a room, please wait");
    //   return false;
    // }

    try {
      showLoading();
      ApiResponse response = await _apiService.joinRoom(roomId);
      await getRoomMembers(roomId);
      //  Get.back();
      if (response.isSuccess) {
        print("printing response");
        print(response.data.toString());

        showSuccess(response.message ?? "");
      } else {
        //  Get.back();
        // showError(response.message ?? "User Detail Retrival failed");
        print("Failed to join room: ${response.message}");
      }
    } catch (e) {
      //  Get.back();
      showError("An error occurred: $e");
    } finally {
      Get.back();
    }
  }

  Future<void> getRoomMembers(String roomId) async {
    try {
      //  showLoading();
      ApiResponse response = await _apiService.getRoomMembers(roomId);
      chatRoomsMembersResponse = response.data;
      //Get.back();
      if (!chatRoomsMembersResponse.error) {
        print("printing response");
        print(chatRoomsMembersResponse.data.toString());

        // showSuccess(chatRoomsMembersResponse.message ?? "");
        //roomMembers.a = chatRoomsMembersResponse.data.members;
        roomMembers.assignAll(chatRoomsMembersResponse.data.members);
        print("room memmber length is ${roomMembers.length}");
        print("object length is ${roomMembers.length}");
        print("object length is ${roomMembers.length}");
        for (var i = 0; i < roomMembers.length; i++) {
          roomMembers[i].agoraUsername;
        }
      } else {
        //Get.back();
        // showError(response.message ?? "User Detail Retrival failed");
        print("Failed to join room: ${chatRoomsMembersResponse.message}");
      }
    } catch (e) {
//Get.back();
      showError("An error occurred: $e");
    }
  }

  ChatRoomMember? findMember(String username) {

    for (final m in roomMembers) {
      print(m.firstName);
      print(m.agoraUsername);
       print(m.firstName);
        print(username);
        print(username);
        print(username);
        print(username);
      if (m.agoraUsername == username) return m;
    }
    return null;
  }
}
