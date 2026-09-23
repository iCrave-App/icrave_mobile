import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/features/chat/domain/models/voice_call_invite.dart';
import 'package:icrave_mobile/features/chat/domain/models/video_call_invite.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/voice_call_invitation_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/voice_call_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/video_call_invitation_controller.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/video_call_controller.dart';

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
  bool _isChatLoggedIn = false;
  bool _isReconnectInProgress = false;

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
      _registerGlobalChatHandlers();

      final storedUser = await _loadStoredUser();

      if (storedUser != null) {
        if (storedUser.agoraUsername?.isNotEmpty == true &&
            storedUser.rtmToken?.isNotEmpty == true) {
          await signInChat(storedUser.agoraUsername!, storedUser.rtmToken!);
        } else {
          log('Missing Agora credentials in stored user data',
              name: 'AgoraChat');
        }
      } else {
        log('No cached user data available for Agora login', name: 'AgoraChat');
      }

      await client.startCallback();
    } catch (e, stackTrace) {
      log("Error initializing chat: $e",
          name: 'AgoraChat', stackTrace: stackTrace);
    }
  }

  Future<UserData?> _loadStoredUser() async {
    try {
      final raw =
          await _secureStorageService.getStringValue(CraveConstants.userData);
      if (raw.isEmpty) {
        return null;
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return UserData.fromJson(decoded);
    } catch (e, stackTrace) {
      log('Failed to decode stored user data: $e',
          name: 'AgoraChat', stackTrace: stackTrace);
      return null;
    }
  }

  Future<void> _persistUser(UserData user) async {
    try {
      await _secureStorageService.setStringValue(
        CraveConstants.userData,
        jsonEncode(user.toJson()),
      );
    } catch (e, stackTrace) {
      log('Failed to persist user data: $e',
          name: 'AgoraChat', stackTrace: stackTrace);
    }
  }

  String? _extractToken(dynamic data) {
    if (data is String && data.isNotEmpty) {
      return data;
    }
    if (data is Map<String, dynamic>) {
      final directToken =
          data['rtmToken'] ?? data['token'] ?? data['rtm_token'] ?? data['rtm'];
      if (directToken is String && directToken.isNotEmpty) {
        return directToken;
      }
      if (directToken is Map<String, dynamic>) {
        for (final key in ['token', 'value']) {
          final value = directToken[key];
          if (value is String && value.isNotEmpty) {
            return value;
          }
        }
      }
      for (final value in data.values) {
        if (value is String && value.isNotEmpty) {
          return value;
        }
      }
    } else if (data is Map) {
      return _extractToken(Map<String, dynamic>.from(data as Map));
    }
    return null;
  }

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
          _isChatLoggedIn = false;
          _scheduleReconnect('connection event handler');
        },
        onConnected: () {
          log("Connected to Agora Chat", name: 'AgoraChat');
          _isChatLoggedIn = true;
        },
      ),
    );
  }

  void _registerGlobalChatHandlers() {
    client.chatManager.addEventHandler(
      'global_call_handler',
      ChatEventHandler(
        onCmdMessagesReceived: _handleGlobalCmdMessages,
      ),
    );
  }

  void _handleGlobalCmdMessages(List<ChatMessage> messages) {
    final voiceInvitationController =
        Get.isRegistered<VoiceCallInvitationController>()
            ? Get.find<VoiceCallInvitationController>()
            : null;
    final videoInvitationController =
        Get.isRegistered<VideoCallInvitationController>()
            ? Get.find<VideoCallInvitationController>()
            : null;

    if (voiceInvitationController == null &&
        videoInvitationController == null) {
      return;
    }

    for (final message in messages) {
      if (message.direction != MessageDirection.RECEIVE) {
        continue;
      }

      final body = message.body;
      if (body is! ChatCmdMessageBody) {
        continue;
      }

      final attributes = <String, dynamic>{};
      if (message.attributes != null) {
        attributes.addAll(Map<String, dynamic>.from(message.attributes!));
      }

      switch (body.action) {
        case 'voice_call_invite':
          final invite = VoiceCallInvite.fromMap(attributes);
          voiceInvitationController?.handleIncomingInvite(invite);
          break;
        case 'voice_call_cancel':
          voiceInvitationController?.dismissInvite();
          break;
        case 'voice_call_decline':
          voiceInvitationController?.dismissInvite();
          final callId = attributes['callId']?.toString();
          if (callId != null && Get.isRegistered<VoiceCallController>()) {
            Get.find<VoiceCallController>().handleRemoteDecline(callId);
          }
          break;
        case 'video_call_invite':
          final invite = VideoCallInvite.fromMap(attributes);
          videoInvitationController?.handleIncomingInvite(invite);
          break;
        case 'video_call_cancel':
          videoInvitationController?.dismissInvite();
          break;
        case 'video_call_decline':
          videoInvitationController?.dismissInvite();
          final callId = attributes['callId']?.toString();
          if (callId != null && Get.isRegistered<VideoCallController>()) {
            Get.find<VideoCallController>().handleRemoteDecline(callId);
          }
          break;
        default:
          break;
      }
    }
  }

  Future<void> _handleTokenRefresh() async {
    try {
      log('Token refresh handler triggered', name: 'AgoraChat');
      final user = await _loadStoredUser();
      if (user != null && user.agoraUsername?.isNotEmpty == true) {
        log(
          'Refreshing token for Agora user ${user.agoraUsername}',
          name: 'AgoraChat',
        );
        final newToken =
            await _refreshAgoraTokenFromBackend(user.agoraUsername!);

        if (newToken != null && newToken.isNotEmpty) {
          log('Applying refreshed token to active session',
              name: 'AgoraChat');
          await client.renewAgoraToken(newToken);

          final updated = user.copyWith(rtmToken: newToken);
          await _persistUser(updated);

          log('Token refreshed successfully', name: 'AgoraChat');
        } else {
          log('Failed to obtain refreshed token from backend',
              name: 'AgoraChat');
        }
      } else {
        log('Token refresh skipped: no stored Agora user', name: 'AgoraChat');
      }
    } catch (e, stackTrace) {
      log('Error handling token refresh: $e',
          name: 'AgoraChat', stackTrace: stackTrace);
    }
  }

  Future<void> signInChat(String userId, String agoraToken) async {
    await _signInChatWithRetry(userId, agoraToken, 0);
  }

  Future<void> _signInChatWithRetry(
      String userId, String agoraToken, int attemptCount) async {
    try {
      log('Attempting Agora login for $userId (attempt ${attemptCount + 1})',
          name: 'AgoraChat');

      await client.loginWithToken(userId, agoraToken);
      log("Login succeeded, userId: $userId", name: 'AgoraChat');
      _isChatLoggedIn = true;
    } on ChatError catch (e) {
      log(
        "Login failed (attempt ${attemptCount + 1}/$maxRetryAttempts): ${e.code} - ${e.description}",
        name: 'AgoraChat',
      );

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
        _isChatLoggedIn = true;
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
    } catch (e, stackTrace) {
      _isChatLoggedIn = false;
      log('Unexpected error during Agora login: $e',
          name: 'AgoraChat', stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<void> _updateStoredToken(String newToken) async {
    try {
      final user = await _loadStoredUser();
      if (user != null) {
        final updated = user.copyWith(rtmToken: newToken);
        await _persistUser(updated);
      }
    } catch (e) {
      log('Error updating stored token: $e', name: 'AgoraChat');
    }
  }

  Future<String?> _refreshAgoraTokenFromBackend(String agoraUsername) async {
    try {
      log('Requesting fresh token for $agoraUsername from backend',
          name: 'AgoraChat');
      ApiResponse response = await _apiService.fetchRtmToken();
      if (response.isSuccess) {
        log('Backend token request succeeded with status ${response.statusCode}',
            name: 'AgoraChat');
        final token = _extractToken(response.data);
        if (token != null && token.isNotEmpty) {
          log('Received refreshed token', name: 'AgoraChat');
          return token;
        }
        log('Backend response did not contain a valid token: ${response.data}',
            name: 'AgoraChat');
        return null;
      } else {
        log(
          'Backend token request failed with status ${response.statusCode} and message ${response.message}',
          name: 'AgoraChat',
        );
        return null;
      }
      // For now, return null - you need to implement this
      // return null;
    } catch (e) {
      log("Error refreshing token from backend: $e", name: 'AgoraChat');
      return null;
    }
  }

  void _scheduleReconnect(String reason) {
    if (_isReconnectInProgress) {
      log('Reconnect already in progress, skipping ($reason)',
          name: 'AgoraChat');
      return;
    }

    _isReconnectInProgress = true;
    Future.microtask(() async {
      try {
        final user = await _loadStoredUser();
        if (user == null || user.agoraUsername?.isNotEmpty != true) {
          log('Reconnect aborted: no stored Agora user', name: 'AgoraChat');
          return;
        }

        log('Attempting reconnect for ${user.agoraUsername} (reason: $reason)',
            name: 'AgoraChat');

        String? token = user.rtmToken;
        if (token == null || token.isEmpty) {
          token = await _refreshAgoraTokenFromBackend(user.agoraUsername!);
          if (token != null && token.isNotEmpty) {
            await _updateStoredToken(token);
          }
        }

        if (token == null || token.isEmpty) {
          log('Reconnect aborted: unable to obtain RTM token',
              name: 'AgoraChat');
          return;
        }

        await _signInChatWithRetry(user.agoraUsername!, token, 0);
      } catch (e, stackTrace) {
        log('Reconnect attempt failed: $e',
            name: 'AgoraChat', stackTrace: stackTrace);
      } finally {
        _isReconnectInProgress = false;
      }
    });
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
      _isChatLoggedIn = false;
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
      if (channelId.trim().isEmpty) {
        throw Exception("Invalid chat identifier. Recipient chat ID cannot be empty.");
      }

      if (client.currentUserId == null) {
        final loggedIn = await ensureLoggedInFromStorage();
        if (!loggedIn) {
          throw Exception('Not logged in to chat service');
        }
      }

      ChatConversationType conversationType =
          isGroup ? ChatConversationType.GroupChat : ChatConversationType.Chat;

      ChatConversation? conversation = await client.chatManager.getConversation(
        channelId,
        type: conversationType,
        createIfNeed: true,
      );

      if (conversation == null) {
        throw Exception("Failed to create conversation for $channelId");
      }

      log("✅ Initialized ${isGroup ? 'group' : 'single'} conversation: $channelId",
          name: 'AgoraChat');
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

      if (client.currentUserId == null) {
        final loggedIn = await ensureLoggedInFromStorage();
        if (!loggedIn) {
          throw Exception('Not logged in to chat service');
        }
      }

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
      log("✅ Successfully initialized chat room conversation: $roomId",
          name: 'AgoraChat');
      return conversation;
    } on ChatError catch (e) {
      log("❌ ChatError ${e.code}: ${e.description}", name: 'AgoraChat');
      rethrow;
    } catch (e) {
      log("❌ Unexpected error in initChatRoomConversation: $e",
          name: 'AgoraChat');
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
        final storedUser = await _loadStoredUser();
        if (storedUser != null &&
            storedUser.agoraUsername?.isNotEmpty == true &&
            storedUser.rtmToken?.isNotEmpty == true) {
          await signInChat(storedUser.agoraUsername!, storedUser.rtmToken!);
        } else {
          throw Exception('User not logged in or not connected');
        }
      }

      // await client.chatRoomManager.joinChatRoom(roomId);
      _joinedRooms.add(roomId);

      log("✅ Successfully joined chat room: $roomId", name: 'AgoraChat');
    } on ChatError catch (e) {
      log("❌ Failed to join chat room $roomId: ${e.code} - ${e.description}",
          name: 'AgoraChat');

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
      log("❌ Failed to leave chat room $roomId: ${e.code} - ${e.description}",
          name: 'AgoraChat');
      // Still remove from our tracking even if API call fails
      _joinedRooms.remove(roomId);
    } catch (e) {
      log("❌ Unexpected error leaving chat room: $e", name: 'AgoraChat');
      _joinedRooms.remove(roomId);
    }
  }

  Future<bool> ensureLoggedInFromStorage() async {
    if (client.currentUserId != null) {
      return true;
    }

    final user = await _loadStoredUser();
    if (user == null) {
      log('No stored user while ensuring login', name: 'AgoraChat');
      return false;
    }
    final userId = user.agoraUsername;
    final token = user.rtmToken;
    if (userId == null || userId.isEmpty || token == null || token.isEmpty) {
      log('Stored user missing Agora credentials', name: 'AgoraChat');
      return false;
    }

    try {
      await signInChat(userId, token);
      return client.currentUserId == userId;
    } catch (e, stackTrace) {
      log('Failed to ensure login: $e',
          name: 'AgoraChat', stackTrace: stackTrace);
      return false;
    }
  }

  Future<bool> ensureFreshLogin() async {
    try {
      final isConnected = await client.isConnected();
      final currentUser = client.currentUserId;
      if (isConnected && currentUser != null) {
        return true;
      }

      final user = await _loadStoredUser();
      if (user == null || user.agoraUsername?.isNotEmpty != true) {
        log('No stored user while refreshing session', name: 'AgoraChat');
        return false;
      }

      String? token = user.rtmToken;
      if (token == null || token.isEmpty) {
        token = await _refreshAgoraTokenFromBackend(user.agoraUsername!);
        if (token != null && token.isNotEmpty) {
          await _updateStoredToken(token);
        }
      } else {
        final refreshed =
            await _refreshAgoraTokenFromBackend(user.agoraUsername!);
        if (refreshed != null && refreshed.isNotEmpty) {
          token = refreshed;
          await _updateStoredToken(token);
        }
      }

      if (token == null || token.isEmpty) {
        log('Unable to acquire token while refreshing session',
            name: 'AgoraChat');
        return await ensureLoggedInFromStorage();
      }

      await signInChat(user.agoraUsername!, token);
      return client.currentUserId == user.agoraUsername;
    } catch (e, stackTrace) {
      log('Error ensuring fresh login: $e',
          name: 'AgoraChat', stackTrace: stackTrace);
      return await ensureLoggedInFromStorage();
    }
  }

  Future<void> ensureLoggedIn(String userId, String token) async {
    final connected = await client.isConnected();
    final alreadyLoggedIn = client.currentUserId == userId;

    if (!connected || !alreadyLoggedIn) {
      print('⚠️ Agora client not connected as $userId, logging in with token');
      await client.loginWithToken(userId, token);
      print('✅ Successfully logged in as $userId');
    } else {
      print('ℹ️ Already connected as ${client.currentUserId}');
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
    try {
      return await client.chatManager.sendMessage(emMessage);
    } on ChatError catch (e) {
      if (e.code == 108) {
        log('Token expired while sending message. Attempting refresh.',
            name: 'AgoraChat');
        final refreshed = await forceRefreshToken();
        if (refreshed) {
          return await client.chatManager.sendMessage(emMessage);
        }
      }
      log('Failed to send message: ${e.code} - ${e.description}',
          name: 'AgoraChat');
      rethrow;
    }
  }

  void dispose() {
    client.removeConnectionEventHandler("token_refresh_handler");
    _joinedRooms.clear();
  }

  Future<bool> forceRefreshToken() async {
    try {
      final user = await _loadStoredUser();
    if (user != null && user.agoraUsername?.isNotEmpty == true) {
      final newToken =
          await _refreshAgoraTokenFromBackend(user.agoraUsername!);

      if (newToken != null && newToken.isNotEmpty) {
          await client.renewAgoraToken(newToken);
          await _updateStoredToken(newToken);
          await ensureLoggedInFromStorage();
          log('Token force refreshed successfully', name: 'AgoraChat');
          return true;
        }
      }
      return false;
    } catch (e) {
      log('Error force refreshing token: $e', name: 'AgoraChat');
      return false;
    }
  }
}
