// import 'dart:async';
//
// import 'package:agora_chat_sdk/agora_chat_sdk.dart';
// import 'package:flutter/services.dart';
// import 'package:icrave_mobile/features/chat/data/agora_chat_config.dart';
// import 'package:icrave_mobile/features/chat/data/message.dart' as msgType;
//
// // services/agora_chat_service.dart
//
//
// class AgoraChatService {
//   static final ChatClient client = ChatClient.getInstance;
//
//   AgoraChatService(){
//
//     initializeChat();
//   }
//
//   Future<void> initializeChat() async {
//
//     await client.init(ChatOptions(
//       appKey: AgoraChatConfig.appKey,
//       autoLogin: true,
//       serverTransfer: true,
//       requireDeliveryAck: true,
//
//     ));
//     await signInChat();
//     await client.startCallback();
//   }
//
//   Future<void> signInChat() async {
//     try {
//       await client.loginWithToken(
//         AgoraChatConfig.userId,
//         AgoraChatConfig.agoraToken,
//       );
//       print("Login succeeded, userId: ${AgoraChatConfig.userId}");
//     } on ChatError catch (e) {
//       print("Login failed, code: ${e.code}, desc: ${e.description}");
//     }
//   }
//
//   void signOutChat() async {
//     try {
//       await client.logout(true);
//       print("Sign out succeeded");
//     } on ChatError catch (e) {
//       print("Sign out failed, code: ${e.code}, desc: ${e.description}");
//     }
//   }
//
//   Future<ChatConversation?> initConversation(String channelId) async {
//     try {
//       ChatConversation? conversation =
//       await client.chatManager.getConversation(channelId);
//       return conversation;
//     } on PlatformException catch (e) {
//       print('Failed to initialize conversation: ${e.message}');
//       return null;
//     }
//   }
//
//   Future<ChatMessage> sendMessage(ChatMessage emMessage) async {
//     return client.chatManager.sendMessage(emMessage);
//   }
// }
//
//  //
