import 'package:get/get.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class RoomsController extends GetxController {
  final RoomsService _apiService = Get.find<RoomsService>();
  var chatRoomRes = Rxn<ChatRoomsResponse>();
  RxList<ChatRoom> chatRooms = <ChatRoom>[].obs;
  final RxBool isJoiningRoom = false.obs;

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
      ApiResponse response = await _apiService.getRooms();
      // Get.back(); 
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
      //Get.back();
      showError("An error occurred: $e");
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
      Get.back();
      if (response.isSuccess) {
        print("printing response");
        print(response.data.toString());

        showSuccess(response.message ?? "");
      } else {
        Get.back();
        // showError(response.message ?? "User Detail Retrival failed");
        print("Failed to join room: ${response.message}");
      }
    } catch (e) {
      Get.back();
      showError("An error occurred: $e");
    }
  }
}
