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
    String? raw =
        await _secureStorageService.getStringValue(CraveConstants.userData);

    if (raw != null) {
      UserData user = UserData.fromJson(jsonDecode(raw));

      print("DEBUG AGORA USER CREDENTIALS ${user.toJson()}");
      final body = user.toJson();
      print(body["rtmToken"]);
      print(body["rtmToken"]);
      print(body["rtmToken"]);
      print(body["rtmToken"]);
      print(body["rtmToken"]);
      print(body["rtmToken"]);

      if (user.agoraUsername?.isNotEmpty == true &&
          user.rtmToken?.isNotEmpty == true) {
        await signInChat(user.agoraUsername!, user.rtmToken!);
      } else {
        print("Missing Agora credentials in user data.");
      }
    } else {
      print("No user data found in secure storage.");
    }

    await client.startCallback();
  }

  Future<void> signInChat(String userId, String agoraToken) async {
    try {
      if (client.currentUserId == userId) {
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        print("Already logged in as $userId");
        return;
      }
      await client.loginWithToken(userId, agoraToken);
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
      print("Login succeeded, userId: $userId");
    } on ChatError catch (e) {
      // if (e.code == ChatErrorCode.userAlreadyLogin) { ... } // use correct enum if available
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      print("Login failed: ${e.code} - ${e.description}");
      rethrow;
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

  Future<ChatConversation> initConversation(String channelId,
      {bool isGroup = false}) async {
    try {

      if(isGroup){

          ChatConversation? conversation = await client.chatManager.getConversation(
        channelId,
        createIfNeed: true,
      );

      if (conversation == null) {
        throw Exception("Failed to create conversation for $channelId");
      }

      return conversation;

      }else{
      ChatConversation? conversation = await client.chatManager.getConversation(
        channelId,
        
        createIfNeed: true,
      );

      if (conversation == null) {
        throw Exception("Failed to create conversation for $channelId");
      }

      return conversation;
      }
    } on PlatformException catch (e) {
      throw Exception("Failed to initialize conversation: ${e.message}");
    }
  }

Future<ChatConversation> initChatRoomConversation(
    String roomId) async {
  try {
    print("🔵 Attempting to join chat room: $roomId");

    // // Ensure client is connected and user is logged in
    // await ensureLoggedIn(userId, token);

    // // Step 2: Join the room
    // await client.chatRoomManager.joinChatRoom(roomId);
    // print("✅ Successfully joined room: $roomId");

    // Step 3: Initialize conversation for messaging
    return await initConversation(roomId, isGroup: true);

  } on ChatError catch (e) {
    print("❌ ChatError ${e.code}: ${e.description}");
    rethrow;
  } catch (e) {
    print("❌ Unexpected error in initChatRoomConversation: $e");
    rethrow;
  }
}

Future<void> ensureLoggedIn(String userId, String token) async {
  final connected = await client.isConnected(); // If it's async

  if (!connected) {
    print("⚠️ Agora client not connected, logging in...$userId.....$token");
    await client.login(userId, token);
    print("✅ Successfully logged in as $userId");
  } else {
    print("ℹ️ Already connected as ${client.currentUserId}");
  }
}






  Future<ChatRoom?> getChatRoom(String channelId) async {
    try {
     
      return client.chatRoomManager.fetchChatRoomInfoFromServer(channelId);
      

    } catch (e) {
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
