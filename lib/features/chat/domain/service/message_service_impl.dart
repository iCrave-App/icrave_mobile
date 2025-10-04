import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/features/chat/domain/repository/message_repository.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/chat/presentation/utils/utils.dart';
import 'package:icrave_mobile/utils/services/internet_connectivity.dart';

class MessageServiceImpl implements MessageService {
  final MessageRepository messageRepository;

  MessageServiceImpl(this.messageRepository);

  @override
  Future<List<Message>?> getMessages(ChatConversation? conversation) async {
    try {
      if (conversation == null) {
        return null;
      }

      final service = Get.isRegistered<AgoraChatService>()
          ? Get.find<AgoraChatService>()
          : null;
      if (service != null) {
        await service.ensureLoggedInFromStorage();
      }

      if (await hasInternetConnection()) {
        try {
          final remote = await conversation.loadMessages();
          final remoteMessages =
              remote.map((chatMsg) => convertMessage(chatMsg)).toList();
          if (remoteMessages.isNotEmpty) {
            await messageRepository.cacheMessages(remoteMessages);
          }
        } catch (e) {
          print('Failed to fetch remote messages: $e');
        }
      }

      return await messageRepository.getLocalMessages(conversation.id);
    } catch (e) {
      print('Failed to load messages: $e');
      return null;
    }
  }

  @override
  Future<void> sendMessage(
      ChatConversation conversation, ChatMessage chatMessage) async {
    conversation.appendMessage(chatMessage);

    AgoraChatService? service;
    if (Get.isRegistered<AgoraChatService>()) {
      service = Get.find<AgoraChatService>();
    }

    if (service != null) {
      await service.ensureLoggedInFromStorage();
      await AgoraChatService.client.chatManager.sendMessage(chatMessage);
    } else {
      await AgoraChatService.client.chatManager.sendMessage(chatMessage);
    }
  }

  @override
  Future<void> cacheLocalMessage(Message message) async {
    await messageRepository.cacheMessages([message]);
  }
}
