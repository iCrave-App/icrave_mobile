import 'dart:developer';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/features/rooms/domain/service/rooms_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class EnhancedRoomsController extends GetxController {
  final RoomsService _apiService = Get.find<RoomsService>();
  final AgoraChatService _agoraChatService = Get.find<AgoraChatService>();
  
  var chatRoomRes = Rxn<ChatRoomsResponse>();
  RxList<ChatRoom> chatRooms = <ChatRoom>[].obs;
  RxList<ChatRoom> joinedRooms = <ChatRoom>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isJoiningRoom = false.obs;
  final RxBool isCreatingRoom = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeRooms();
  }

  Future<void> _initializeRooms() async {
    // await getRooms();
    await _syncJoinedRooms();
  }

  // Future<void> getRooms() async {
  //   try {
  //     isLoading.value = true;
  //     errorMessage.value = '';
      
  //     ApiResponse response = await _apiService.getRooms();
      
  //     if (response.isSuccess) {
  //       log('Rooms response: ${response.data}');
  //       chatRoomRes.value = response.data;
  //       chatRooms.assignAll(chatRoomRes.value!.data.data);
  //     } else {
  //       errorMessage.value = response.message ?? 'Failed to load rooms';
  //       showError(errorMessage.value);
  //     }
  //   } catch (e) {
  //     errorMessage.value = 'An error occurred: $e';
  //     showError(errorMessage.value);
  //     log('Error getting rooms: $e');
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  Future<void> _syncJoinedRooms() async {
    try {
      final agoraJoinedRooms = _agoraChatService.joinedRooms;
      joinedRooms.clear();
      
      for (final roomId in agoraJoinedRooms) {
        final room = chatRooms.firstWhereOrNull((r) => r.id == roomId);
        if (room != null) {
          joinedRooms.add(room);
        }
      }
    } catch (e) {
      log('Error syncing joined rooms: $e');
    }
  }

  Future<bool> joinRoom(String roomId) async {
    if (isJoiningRoom.value) {
      log('Already joining a room, please wait');
      return false;
    }

    try {
      isJoiningRoom.value = true;
      
      // Check if already joined
      if (_agoraChatService.isInChatRoom(roomId)) {
        showSuccess('Already in this room');
        return true;
      }

      // Join room via API first
      ApiResponse response = await _apiService.joinRoom(roomId);
      
      if (!response.isSuccess) {
        showError(response.message ?? 'Failed to join room');
        return false;
      }

      // Join room in Agora
      await _agoraChatService.joinChatRoom(roomId);
      
      // Update local state
      final room = chatRooms.firstWhereOrNull((r) => r.id == roomId);
      if (room != null && !joinedRooms.contains(room)) {
        joinedRooms.add(room);
      }

      showSuccess('Successfully joined room');
      return true;
      
    } catch (e) {
      log('Error joining room: $e');
      showError('Failed to join room: $e');
      return false;
    } finally {
      isJoiningRoom.value = false;
    }
  }

  Future<bool> leaveRoom(String roomId) async {
    try {
      // Leave room in Agora
      await _agoraChatService.leaveChatRoom(roomId);
      
      // Update local state
      joinedRooms.removeWhere((room) => room.id == roomId);
      
      showSuccess('Left room successfully');
      return true;
      
    } catch (e) {
      log('Error leaving room: $e');
      showError('Failed to leave room: $e');
      return false;
    }
  }

  // Future<bool> createRoom({
  //   required String name,
  //   required String description,
  //   String? category,
  //   bool isPrivate = false,
  //   int maxMembers = 100,
  // }) async {
  //   if (isCreatingRoom.value) return false;

  //   try {
  //     isCreatingRoom.value = true;
      
  //     // Create room via API
  //     ApiResponse response = await _apiService.createRoom({
  //       'name': name,
  //       'description': description,
  //       'category': category,
  //       'isPrivate': isPrivate,
  //       'maxMembers': maxMembers,
  //     });

  //     if (!response.isSuccess) {
  //       showError(response.message ?? 'Failed to create room');
  //       return false;
  //     }

  //     final roomData = response.data;
  //     final roomId = roomData['id']?.toString();
      
  //     if (roomId == null) {
  //       showError('Invalid room data received');
  //       return false;
  //     }

  //     // Create room in Agora (this will be handled by backend)
  //     // The backend should create the Agora chat room and return the room ID
      
  //     // Refresh rooms list
  //     await getRooms();
      
  //     // Auto-join the created room
  //     await joinRoom(roomId);
      
  //     showSuccess('Room created successfully');
  //     return true;
      
  //   } catch (e) {
  //     log('Error creating room: $e');
  //     showError('Failed to create room: $e');
  //     return false;
  //   } finally {
  //     isCreatingRoom.value = false;
  //   }
  // }

  Future<List<String>> getRoomParticipants(String roomId) async {
    try {
      // Get room info from Agora
      final roomInfo = await _agoraChatService.getChatRoom(roomId);
      if (roomInfo != null) {
        return roomInfo.memberList ?? [];
      }
      return [];
    } catch (e) {
      log('Error getting room participants: $e');
      return [];
    }
  }

  Future<void> refreshRooms() async {
    // await getRooms();
    await _syncJoinedRooms();
  }

  bool isRoomJoined(String roomId) {
    return _agoraChatService.isInChatRoom(roomId);
  }

  ChatRoom? getRoomById(String roomId) {
    return chatRooms.firstWhereOrNull((room) => room.id == roomId);
  }

  List<ChatRoom> getJoinedRooms() {
    return joinedRooms.toList();
  }

  List<ChatRoom> getAvailableRooms() {
    return chatRooms.where((room) => !isRoomJoined(room.id)).toList();
  }

  @override
  void onClose() {
    // Leave all joined rooms when controller is disposed
    for (final room in joinedRooms) {
      _agoraChatService.leaveChatRoom(room.id).catchError((e) {
        log('Error leaving room ${room.id}: $e');
      });
    }
    super.onClose();
  }
}