import 'package:dio/dio.dart' as DIO;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:image_picker/image_picker.dart';

class RoomsController extends GetxController {
  final RoomsService _apiService = Get.find<RoomsService>();
  var chatRoomRes = Rxn<ChatRoomsResponse>();
  RxList<ChatRoom> chatRooms = <ChatRoom>[].obs;
  final RxBool isJoiningRoom = false.obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final currentPage = 1.obs;
  final hasMore = true.obs;
  final int limit = 6;
  final groupNameCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  final categoryId = TextEditingController();
  final roomType = TextEditingController();

  final Rx<XFile?> image = Rx<XFile?>(null);

  @override
  void onInit() {
    super.onInit();
    print("loaddinggg rooms for you");
    print("loaddinggg rooms for you");
    print("loaddinggg rooms for you");
    _initializeRooms();
  }

  @override
  void onClose() {
    groupNameCtrl.dispose();
    descriptionCtrl.dispose();
    categoryId.dispose();
    roomType.dispose();
    super.onClose();
  }

  Future<void> _initializeRooms() async {
    await getRooms();
  }

  Future<void> getRooms() async {
    isLoading.value = true;
    currentPage.value = 1;
    hasMore.value = true;
    showLoading();
    try {
      var queryParams = {"page": 1, "limit": limit};
      ApiResponse response = await _apiService.getRooms(queryParams);
      NavigationService().pop();
      // Get.back();
      if (response.isSuccess) {
        print("printing response");
        print("Rooms response: ${response.data.toString()}");
        print(response.data.toString());
        chatRoomRes.value = response.data;
        chatRooms.assignAll(chatRoomRes.value!.data.data);
        if (chatRoomRes.value!.data.data.length < limit) hasMore.value = false;
      } else {
        showError(response.message ?? "User Detail Retrival failed");
      }
    } catch (e) {
      //Get.back();
      showError("An error occurred: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreChatRooms() async {
    if (isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    try {
      final nextPage = currentPage.value + 1;
      var queryParams = {"page": nextPage, "limit": limit};
      ApiResponse response = await _apiService.getRooms(queryParams);
      if (response.isSuccess) {
        chatRoomRes.value = response.data;
        var data = chatRoomRes.value!.data.data;
        if (data.isNotEmpty) {
          chatRooms.addAll(data);
          currentPage.value = nextPage;
        }
        if (data.length < limit) hasMore.value = false;
      } else {
        showError(response.message ?? "Failed To load More ChatRooms");
      }
    } catch (e, trace) {
      print("get More chat rooms failed $e, $trace");
    } finally {
      isLoadingMore.value = false;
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

  Future<DIO.MultipartFile?> convertImageToMultipart() async {
    final XFile? selectedImage = image.value;
    if (selectedImage == null) return null;

    return await DIO.MultipartFile.fromFile(
      selectedImage.path,
      filename: selectedImage.name,
    );
  }

  Future<DIO.FormData> _createRoomData() async {
    final multipartFileImage = await convertImageToMultipart();

    Map<String, dynamic> data = {
      "groupName": groupNameCtrl.text,
      "description": descriptionCtrl.text,
      "categoryId": categoryId.text,
      "roomType": roomType.text,
    };

    DIO.FormData formData = DIO.FormData.fromMap(data);
    if (multipartFileImage != null) {
      formData.files.add(
        MapEntry('avatar', multipartFileImage),
      );
    }
    return formData;
  }

  Future<void> createRoom() async {
    showLoading();
    try {
      ApiResponse response =
          await _apiService.createRoom(await _createRoomData());
      NavigationService().pop();
      if (response.isSuccess) {
        showSuccess(response.message ?? "Room created successfully");
        getRooms();
      } else {
        showError(response.message ?? " failed to create room");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }
}
