import 'dart:async';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/services.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as msgType;
import 'package:icrave_mobile/utils/constants/crave_constants.dart';

// services/agora_chat_service.dart


class AgoraChatService {
  static final ChatClient client = ChatClient.getInstance;

  AgoraChatService(){
    initializeChat();
  }

  Future<void> initializeChat() async {

    await client.init(ChatOptions(
      appKey: CraveConstants.appKey,
      autoLogin: true,
      serverTransfer: true,
      requireDeliveryAck: true,

    ));
   UserData? user= CraveConstants.user;
    await signInChat(user!.id,user!.rtcToken!);
    await client.startCallback();
  }

  Future<void> signInChat(String userId, String agoraToken) async {
    try {
      await client.loginWithToken(
       userId,
        agoraToken,
      );
      print("Login succeeded, userId: ${userId}");
    } on ChatError catch (e) {
      print("Login failed, code: ${e.code}, desc: ${e.description}");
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

  Future<ChatConversation?> initConversation(String channelId) async {
    try {
      ChatConversation? conversation =
      await client.chatManager.getConversation(channelId,createIfNeed: true);
      return conversation;
    } on PlatformException catch (e) {
      print('Failed to initialize conversation: ${e.message}');
      return null;
    }
  }


  Future<ChatCursorResult<ChatMessage>?> loadSingleUpdatedMessages(String channelId) async {
    try {
    ChatCursorResult<ChatMessage> result = await client.chatManager.fetchHistoryMessagesByOption(
        channelId,
        ChatConversationType.Chat,
        pageSize: 30,   );
      return result;
    } on PlatformException catch (e) {
      print('Failed to fetch updated messages: ${e.message}');
      return null;
    }
  }

  Future<ChatCursorResult<ChatMessage>?> loadRoomUpdatedMessages(String channelId) async {
    try {
      ChatCursorResult<ChatMessage> result = await client.chatManager.fetchHistoryMessagesByOption(
        channelId,
        ChatConversationType.ChatRoom,
        pageSize: 30,   );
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

 //
