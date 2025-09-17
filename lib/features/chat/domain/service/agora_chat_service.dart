import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as msgType;
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

import '../../../../utils/services/backend/api_response_model.dart';
import 'chat_service.dart';

// services/agora_chat_service.dart

class AgoraChatService {
  static final ChatClient client = ChatClient.getInstance;
  SecureStorageService _secureStorageService = SecureStorageService();
  final ChatService _apiService = Get.find<ChatService>();

  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);

 final Set<String> _joinedRooms = <String>{};

  AgoraChatService() {
    initializeChat();
  }

  Future<void> initializeChat() async {
    try {
      await client.init(ChatOptions(
          appKey: CraveConstants.appKey,
          autoLogin: true,
          serverTransfer: true,
          requireDeliveryAck: true,
          debugMode: true));

      _setupTokenRefreshHandlers();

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
    } catch (e, stackTrace) {
      log("Error initializing chat: $e",
          name: 'AgoraChat', stackTrace: stackTrace);
    }
  }

  // Future<bool> _canConnectToAgoraServers() async {
  //   try {
  //     await client.getServerConfigs();
  //     return true;
  //   } catch (e) {
  //     log("Cannot connect to Agora servers: $e", name: 'AgoraChat');
  //     return false;
  //   }
  // }

  void _setupTokenRefreshHandlers() {
    client.addConnectionEventHandler(
      "token_refresh_handler",
      ConnectionEventHandler(
        onTokenWillExpire: () async {
          log("Token will expire soon, refreshing...", name: 'AgoraChat');
          await _handleTokenRefresh();
        },
        onTokenDidExpire: () async {
          log("Token expired, refreshing...", name: 'AgoraChat');
          await _handleTokenRefresh();
        },
        onDisconnected: () {
          log("Disconnected from Agora Chat", name: 'AgoraChat');
        },
        onConnected: () {
          log("Connected to Agora Chat", name: 'AgoraChat');
        },
      ),
    );
  }

  Future<void> _handleTokenRefresh() async {
    try {
      String? rawUserData =
          await _secureStorageService.getStringValue(CraveConstants.userData);
      if (rawUserData != null) {
        UserData user = UserData.fromJson(jsonDecode(rawUserData));

        if (user.agoraUsername?.isNotEmpty == true) {
          // Get new token from your backend
          String? newToken =
              await _refreshAgoraTokenFromBackend(user.agoraUsername!);

          if (newToken != null) {
            await client.renewAgoraToken(newToken);

            user = user.copyWith(rtmToken: newToken);
            await _secureStorageService.setStringValue(
                CraveConstants.userData, jsonEncode(user.toJson()));

            log("Token refreshed successfully", name: 'AgoraChat');
          } else {
            log("Failed to get new token from backend", name: 'AgoraChat');
          }
        }
      }
    } catch (e, stackTrace) {
      log("Error handling token refresh: $e",
          name: 'AgoraChat', stackTrace: stackTrace);
    }
  }

  Future<void> signInChat(String userId, String agoraToken) async {
    await _signInChatWithRetry(userId, agoraToken, 0);
  }

  Future<void> _signInChatWithRetry(
      String userId, String agoraToken, int attemptCount) async {
    try {
      if (client.currentUserId == userId) {
        log("Already logged in as $userId", name: 'AgoraChat');
        return;
      }

      await client.loginWithToken(userId, agoraToken);
      log("Login succeeded, userId: $userId", name: 'AgoraChat');
    } on ChatError catch (e) {
      log("Login failed: ${e.code} - ${e.description}", name: 'AgoraChat');

      if (e.code == 108 && attemptCount < maxRetryAttempts) {
        log("Token expired, attempting refresh (attempt ${attemptCount + 1}/$maxRetryAttempts)",
            name: 'AgoraChat');

        String? newToken = await _refreshAgoraTokenFromBackend(userId);

        if (newToken != null) {
          await Future.delayed(retryDelay);

          await _updateStoredToken(newToken);

          await _signInChatWithRetry(userId, newToken, attemptCount + 1);
        } else {
          log("Failed to refresh token, cannot retry login", name: 'AgoraChat');
          rethrow;
        }
      } else if (e.code == 304 && attemptCount < maxRetryAttempts) {
        log("Server configuration error, retrying (attempt ${attemptCount + 1}/$maxRetryAttempts)",
            name: 'AgoraChat');

        await Future.delayed(Duration(seconds: 3));
        await _signInChatWithRetry(userId, agoraToken, attemptCount + 1);
      } else if (e.code == 200) {
        log("User already logged in: $userId", name: 'AgoraChat');
        return;
      } else if (e.code == 204) {
        // Invalid username or password
        log("Invalid credentials for user: $userId", name: 'AgoraChat');
        throw Exception("Invalid Agora credentials");
      } else if (e.code == 2) {
        if (attemptCount < maxRetryAttempts) {
          log("Network error, retrying (attempt ${attemptCount + 1}/$maxRetryAttempts)",
              name: 'AgoraChat');
          await Future.delayed(Duration(seconds: 2));
          await _signInChatWithRetry(userId, agoraToken, attemptCount + 1);
        } else {
          log("Network error - max retries exceeded", name: 'AgoraChat');
          rethrow;
        }
      } else {
        log("Unhandled error code ${e.code}: ${e.description}",
            name: 'AgoraChat');
        rethrow;
      }
    }
  }

  Future<void> _updateStoredToken(String newToken) async {
    try {
      String? rawUserData =
          await _secureStorageService.getStringValue(CraveConstants.userData);
      if (rawUserData != null) {
        UserData user = UserData.fromJson(jsonDecode(rawUserData));
        user = user.copyWith(rtmToken: newToken);
        await _secureStorageService.setStringValue(
            CraveConstants.userData, jsonEncode(user.toJson()));
      }
    } catch (e) {
      log("Error updating stored token: $e", name: 'AgoraChat');
    }
  }

  // Future<void> signInChat(String userId, String agoraToken) async {
  //   try {
  //     if (client.currentUserId == userId) {
  //       print("Already logged in as $userId");

  //       return;
  //     }
  //     await client.loginWithToken(userId, agoraToken);
  //     print("Login succeeded, userId: $userId");
  //   } on ChatError catch (e) {
  //     if (e.code == 108) {
  //       print("Token expired, attempting to refresh...");
  //       bool refreshed = await _refreshAgoraToken(userId);
  //       if (refreshed) {
  //         await _retryLoginWithNewToken(userId);
  //       } else {
  //         print("Failed to refresh token");
  //         rethrow;
  //       }
  //     } else {
  //       print("Login failed: ${e.code} - ${e.description}");
  //       rethrow;
  //     }
  //   }
  // }

  Future<String?> _refreshAgoraTokenFromBackend(String agoraUsername) async {
    try {
      // ApiResponse response = await _apiService.fetchRtcToken(agoraUsername); 

      ApiResponse response = await _apiService.fetchRtmToken();
      if (response.isSuccess) {
        // log("TODO: Implement backend token refresh for user: $agoraUsername",
        //     name: 'AgoraChat');
          log( " token from HEHEHe ${response.data.toString()}");
        return response.data.toString();
      } else {
        return null;
      }

      // For now, return null - you need to implement this

      // return null;
    } catch (e) {
      log("Error refreshing token from backend: $e", name: 'AgoraChat');
      return null;
    }
  }

  // void signOutChat() async {
  //   try {
  //     client.removeConnectionEventHandler("token_refresh_handler");
  //     await client.logout(true);
  //     print("Sign out succeeded");
  //   } on ChatError catch (e) {
  //     print("Sign out failed, code: ${e.code}, desc: ${e.description}");
  //   }
  // }


   void signOutChat() async {
    try {
      client.removeConnectionEventHandler("token_refresh_handler");
      
      // Leave all joined rooms before logout
      for (String roomId in _joinedRooms.toList()) {
        await leaveChatRoom(roomId);
      }
      _joinedRooms.clear();
      
      await client.logout(true);
      print("Sign out succeeded");
    } on ChatError catch (e) {
      print("Sign out failed, code: ${e.code}, desc: ${e.description}");
    }
  }


  // Future<ChatConversation> initConversation(String channelId,
  //     {bool isGroup = false}) async {
  //   try {

  //     if(isGroup){

  //         ChatConversation? conversation = await client.chatManager.getConversation(
  //       channelId,
  //       createIfNeed: true,
  //     );

  //     if (conversation == null) {
  //       throw Exception("Failed to create conversation for $channelId");
  //     }

  //     return conversation;

  //     }else{
  //     ChatConversation? conversation = await client.chatManager.getConversation(
  //       channelId,
        
  //       createIfNeed: true,
  //     );

  //     if (conversation == null) {
  //       throw Exception("Failed to create conversation for $channelId");
  //     }

  //     return conversation;
  //     }
  //   } on PlatformException catch (e) {
  //     throw Exception("Failed to initialize conversation: ${e.message}");
  //   }
  // }

 Future<ChatConversation> initConversation(String channelId,
      {bool isGroup = false}) async {
    try {
      ChatConversationType conversationType = isGroup 
          ? ChatConversationType.GroupChat 
          : ChatConversationType.Chat;

      ChatConversation? conversation = await client.chatManager.getConversation(
        channelId,
        type: conversationType,
        createIfNeed: true,
      );

      if (conversation == null) {
        throw Exception("Failed to create conversation for $channelId");
      }

      log("✅ Initialized ${isGroup ? 'group' : 'single'} conversation: $channelId", name: 'AgoraChat');
      return conversation;
    } on PlatformException catch (e) {
      throw Exception("Failed to initialize conversation: ${e.message}");
    }
  }



// Future<ChatConversation> initChatRoomConversation(
//     String roomId) async {
//   try {
//     print("🔵 Attempting to join chat room: $roomId");

//     // // Ensure client is connected and user is logged in
//     // await ensureLoggedIn(userId, token);

//     // // Step 2: Join the room
//     // await client.chatRoomManager.joinChatRoom(roomId);
//     // print("✅ Successfully joined room: $roomId");

//     // Step 3: Initialize conversation for messaging
//     return await initConversation(roomId, isGroup: true);

//   } on ChatError catch (e) {
//     print("❌ ChatError ${e.code}: ${e.description}");
//     rethrow;
//   } catch (e) {
//     print("❌ Unexpected error in initChatRoomConversation: $e");
//     rethrow;
//   }
// } 

 Future<ChatConversation> initChatRoomConversation(String roomId) async {
    try {
      log("🔵 Initializing chat room conversation: $roomId", name: 'AgoraChat');

      // First join the room if not already joined
      await joinChatRoom(roomId);

      // Then create/get the conversation for the room
      ChatConversation? conversation = await client.chatManager.getConversation(
        roomId,
        type: ChatConversationType.ChatRoom,
        createIfNeed: true,
      );

      if (conversation == null) {
        throw Exception("Failed to create chat room conversation for $roomId");
      }

      log("✅ Successfully initialized chat room conversation: $roomId", name: 'AgoraChat');
      return conversation;

    } on ChatError catch (e) {
      log("❌ ChatError ${e.code}: ${e.description}", name: 'AgoraChat');
      rethrow;
    } catch (e) {
      log("❌ Unexpected error in initChatRoomConversation: $e", name: 'AgoraChat');
      rethrow;
    }
  }



 Future<void> joinChatRoom(String roomId) async {
    try {
      // Check if already joined
      if (_joinedRooms.contains(roomId)) {
        log("Already joined room: $roomId", name: 'AgoraChat');
        return;
      }

      log("🚪 Joining chat room: $roomId", name: 'AgoraChat');
      
      // Ensure user is logged in
      if (client.currentUserId == null || !await client.isConnected()) {
        throw Exception("User not logged in or not connected");
      }

      await client.chatRoomManager.joinChatRoom(roomId);
      _joinedRooms.add(roomId);
      
      log("✅ Successfully joined chat room: $roomId", name: 'AgoraChat');
    } on ChatError catch (e) {
      log("❌ Failed to join chat room $roomId: ${e.code} - ${e.description}", name: 'AgoraChat');
      
      // Handle specific error codes
      if (e.code == 602) {
        throw Exception("Chat room does not exist: $roomId");
      } else if (e.code == 601) {
        throw Exception("Already in chat room: $roomId");
      } else if (e.code == 108) {
        throw Exception("Token expired. Please refresh and try again.");
      }
      
      rethrow;
    } catch (e) {
      log("❌ Unexpected error joining chat room: $e", name: 'AgoraChat');
      rethrow;
    }
  }


   Future<void> leaveChatRoom(String roomId) async {
    try {
      if (!_joinedRooms.contains(roomId)) {
        log("Not in room $roomId, nothing to leave", name: 'AgoraChat');
        return;
      }

      log("🚪 Leaving chat room: $roomId", name: 'AgoraChat');
      
      await client.chatRoomManager.leaveChatRoom(roomId);
      _joinedRooms.remove(roomId);
      
      log("✅ Successfully left chat room: $roomId", name: 'AgoraChat');
    } on ChatError catch (e) {
      log("❌ Failed to leave chat room $roomId: ${e.code} - ${e.description}", name: 'AgoraChat');
      // Still remove from our tracking even if API call fails
      _joinedRooms.remove(roomId);
    } catch (e) {
      log("❌ Unexpected error leaving chat room: $e", name: 'AgoraChat');
      _joinedRooms.remove(roomId);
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
       return null;
    }
  }

   bool isInChatRoom(String roomId) {
    return _joinedRooms.contains(roomId);
  }

  // ✅ ADDED: Get joined rooms
  Set<String> get joinedRooms => Set.unmodifiable(_joinedRooms);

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

  void dispose() {
    client.removeConnectionEventHandler("token_refresh_handler");
     _joinedRooms.clear();
  }

  Future<bool> forceRefreshToken() async {
    try {
      String? rawUserData =
          await _secureStorageService.getStringValue(CraveConstants.userData);
      if (rawUserData != null) {
        UserData user = UserData.fromJson(jsonDecode(rawUserData));

        if (user.agoraUsername?.isNotEmpty == true) {
          String? newToken =
              await _refreshAgoraTokenFromBackend(user.agoraUsername!);

          if (newToken != null) {
            await client.renewAgoraToken(newToken);
            await _updateStoredToken(newToken);
            log("Token force refreshed successfully", name: 'AgoraChat');
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      log("Error force refreshing token: $e", name: 'AgoraChat');
      return false;
    }
  }
}
