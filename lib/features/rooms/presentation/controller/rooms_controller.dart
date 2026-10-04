import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:icrave_mobile/features/rooms/data/chat_room_members_response.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';

class RoomsController extends GetxController {
  final RoomsService _apiService = Get.find<RoomsService>();
  var chatRoomRes = Rxn<ChatRoomsResponse>();
  RxList<ChatRoom> chatRooms = <ChatRoom>[].obs;
  RxList<Category> categories = <Category>[].obs;
  RxnString selectedCategoryId = RxnString(null);

  final RxBool isJoiningRoom = false.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  final RxInt currentPage = 1.obs;
  final int limit = 10;

  late ChatRoomMembersResponse chatRoomsMembersResponse;
  final RxList<ChatRoomMember> roomMembers = <ChatRoomMember>[].obs;

  @override
  void onInit() {
    super.onInit();
    _initializeRooms();
  }

  Future<void> _initializeRooms() async {
    await fetchCategories();
    await getRooms(refresh: true);
  }

  Future<void> fetchCategories() async {
    try {
      ApiResponse response = await _apiService.getCategories();
      if (response.isSuccess && response.data != null) {
        List<dynamic> list = response.data;
        categories.assignAll(list.map((c) => Category.fromJson(c)).toList());
      }
    } catch (e) {
      print("Error fetching categories: $e");
    }
  }

  Future<void> filterByCategory(String? categoryId) async {
    if (selectedCategoryId.value == categoryId) return;
    selectedCategoryId.value = categoryId;
    await getRooms(refresh: true);
  }

  Future<void> getRooms({bool refresh = false}) async {
    try {
      if (refresh) {
        currentPage.value = 1;
        hasMore.value = true;
        isLoading.value = true;
      } else {
        if (!hasMore.value || isLoadingMore.value) return;
        isLoadingMore.value = true;
      }

      ApiResponse<ChatRoomsResponse> response = await _apiService.getRooms(
        page: currentPage.value,
        limit: limit,
        categoryId: selectedCategoryId.value,
      );

      if (response.isSuccess && response.data != null) {
        chatRoomRes.value = response.data;
        List<ChatRoom> newRooms = response.data!.data.data;
        Metadata metadata = response.data!.data.metadata;

        if (refresh) {
          chatRooms.assignAll(newRooms);
        } else {
          chatRooms.addAll(newRooms);
        }

        hasMore.value = currentPage.value < metadata.lastPage;
      } else {
        if (refresh) {
          showError(response.message ?? "Failed to retrieve rooms");
        }
      }
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreRooms() async {
    if (hasMore.value && !isLoadingMore.value && !isLoading.value) {
      currentPage.value++;
      await getRooms(refresh: false);
    }
  }

  Future<bool> createRoom(dio.FormData formData) async {
    try {
      showLoading();
      ApiResponse response = await _apiService.createRoom(formData);
      Get.back();
      if (response.isSuccess) {
        SoundService.instance.playRoomJoinSound();
        showSuccess(response.message?.isNotEmpty == true ? response.message! : "Room created successfully!");
        await getRooms(refresh: true);
        return true;
      } else {
        showError(response.message?.isNotEmpty == true ? response.message! : "Failed to create room");
        return false;
      }
    } catch (e) {
      Get.back();
      showError("An error occurred creating room: $e");
      return false;
    }
  }

  Future<void> joinRoom(String roomId) async {
    try {
      showLoading();
      ApiResponse response = await _apiService.joinRoom(roomId);
      await getRoomMembers(roomId);
      if (response.isSuccess) {
        SoundService.instance.playRoomJoinSound();
        showSuccess(response.message?.isNotEmpty == true ? response.message! : "Joined room successfully");
      } else {
        print("Failed to join room: ${response.message}");
      }
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      Get.back();
    }
  }

  Future<void> getRoomMembers(String roomId) async {
    try {
      ApiResponse response = await _apiService.getRoomMembers(roomId);
      if (response.isSuccess && response.data != null && response.data is ChatRoomMembersResponse) {
        chatRoomsMembersResponse = response.data as ChatRoomMembersResponse;
        if (!chatRoomsMembersResponse.error) {
          roomMembers.assignAll(chatRoomsMembersResponse.data.members);
        } else {
          roomMembers.clear();
        }
      } else {
        roomMembers.clear();
      }
    } catch (e) {
      print("Error getting room members: $e");
      roomMembers.clear();
    }
  }

  ChatRoomMember? findMember(String username) {
    for (final m in roomMembers) {
      if (m.agoraUsername == username) return m;
    }
    return null;
  }
}
