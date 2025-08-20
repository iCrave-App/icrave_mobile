import 'dart:async';
import 'dart:convert';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as msgType;
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

// services/agora_chat_service.dart

class AgoraChatService {
  static final ChatClient client = ChatClient.getInstance;
  SecureStorageService _secureStorageService = SecureStorageService();

  AgoraChatService() {
    initializeChat();
  }

    Future<void> initializeChat() async {
    await client.init(ChatOptions(
        appKey: CraveConstants.appKey,
        autoLogin: true,
        serverTransfer: true,
        requireDeliveryAck: true,
        debugMode: true));

    // Get fresh UserData from secure storage
    String? raw = await _secureStorageService.getStringValue(CraveConstants.userData);

    if (raw != null) {
      UserData user = UserData.fromJson(jsonDecode(raw));                                                                                                                                                                                                                  

      print("DEBUG AGORA USER CREDENTIALS ${user.toJson()}");
      var body = user.toJson;
      print(body()["interests"]);
      print(body()["onboardingResponses"]);


      await signInChat(user.agoraUsername!, user.rtmToken!);
    } else {
      print("No user data found in secure storage.");
    }

    await client.startCallback();
  }

  Future<void> signInChat(String userId, String agoraToken) async {
    try {
      print("Attempting login with userId: ${userId} and token: ${agoraToken}");

      await client.loginWithToken(
        userId,
        agoraToken,
      );

      print("Login succeeded, userId: ${userId}");
    } on ChatError catch (e) {
      if (e.code == 200) {
        // Already logged in – force logout and retry
        await ChatClient.getInstance.logout(true);
        await client.loginWithToken(
          userId,
          agoraToken,
        );

      } else {
        print("Login failed: ${e.code} - ${e.description}");
      }
    }
  }

  void signOutChat() async {
    try {
      await client.logout(true);
      print("Sign out succeeded");
    } on ChatError catch (e) {
      print("Sign out failed, code: ${e.code}, desc: ${e.description}");
    }
  }

  Future<ChatConversation?> initConversation(String channelId,
      {bool isGroup = false}) async {
    try {
      ChatConversation? conversation = await client.chatManager.getConversation(
          channelId,
          type: isGroup
              ? ChatConversationType.ChatRoom
              : ChatConversationType.Chat,
          createIfNeed: true);
      return conversation;
    } on PlatformException catch (e) {
      print('Failed to initialize conversation: ${e.message}');
      return null;
    }
  }

  Future<ChatConversation?> initChatRoomConversation(String channelId) async {
    try {
      await client.chatRoomManager.joinChatRoom(channelId);

      ChatConversation? conversation =
          await initConversation(channelId, isGroup: true);

      return conversation;
    } on PlatformException catch (e) {
      print('Failed to initialize conversation: ${e.message}');

      return null;
    } on ChatError catch (e) {
      if (e.code == 705) {
        final chatRoom = await client.chatRoomManager.createChatRoom(
          channelId,
          desc: "Food lovers chat",
          maxUserCount: 300,
          members: [],
        );
        print("chat room Id ${chatRoom.roomId} created");
        return loadGroupConversations(chatRoom.roomId);
      }
    }
  }

  Future<ChatRoom?> getChatRoom(String channelId)async{
    try{
      return client.chatRoomManager.fetchChatRoomInfoFromServer(channelId);
    }catch(e){
      showError("Error occurred ${e}");
    }
  }

  Future<ChatConversation?> loadGroupConversations(String channelId) async {
    ChatConversation? conversation =
        await initConversation(channelId, isGroup: true);
    return conversation;
  }

  Future<ChatCursorResult<ChatMessage>?> loadSingleUpdatedMessages(
      String channelId) async {
    try {
      ChatCursorResult<ChatMessage> result =
          await client.chatManager.fetchHistoryMessagesByOption(
        channelId,
        ChatConversationType.Chat,
        pageSize: 30,
      );
      return result;
    } on PlatformException catch (e) {
      print('Failed to fetch updated messages: ${e.message}');
      return null;
    }
  }

  Future<ChatCursorResult<ChatMessage>?> loadRoomUpdatedMessages(
      String channelId) async {
    try {
      ChatCursorResult<ChatMessage> result =
          await client.chatManager.fetchHistoryMessagesByOption(
        channelId,
        ChatConversationType.ChatRoom,
        pageSize: 30,
      );
      return result;
    } on PlatformException catch (e) {
      print('Failed to fetch updated messages: ${e.message}');
      return null;
    }
  }

  Future<ChatMessage> sendMessage(ChatMessage emMessage) async {
    return client.chatManager.sendMessage(emMessage);
  }
}





