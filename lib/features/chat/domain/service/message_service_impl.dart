import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:dio/dio.dart' as dio;
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/repository/message_repository.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/internet_connectivity.dart';

class MessageServiceImpl implements MessageService {
  final MessageRepository messageRepository;
 // final AgoraChatService agoraChatService = Get.find<AgoraChatService>();

  MessageServiceImpl(this.messageRepository);

  @override
  Future<List<Message>?> getMessages(ChatConversation? conversation) async {
    try {
      if (await hasInternetConnection() && conversation != null) {
        List<ChatMessage> remote = await conversation.loadMessages();
        List<Message> remoteMessages = remote
            .map((chatMsg) => Message.fromJson(chatMsg.toJson()))
            .toList();
        await messageRepository.cacheMessages(remoteMessages);
      }
      return await messageRepository.getLocalMessages(conversation!.id);
    } catch (e) {
      print('Failed to load messages: $e');
      return null;
    }
  }

  @override
  Future<void> sendMessage(
      ChatConversation conversation, ChatMessage chatMessage) async {
    await messageRepository
        .cacheMessages([Message.fromJson(chatMessage.toJson())]);
    conversation.appendMessage(chatMessage);
    //await agoraChatService.sendMessage(chatMessage);
  }


}
