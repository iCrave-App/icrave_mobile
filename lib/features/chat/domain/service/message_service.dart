import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';

abstract class MessageService {
  Future<List<Message>?> getMessages(ChatConversation? conversation);
  Future<void> sendMessage(ChatConversation conversation, ChatMessage chatMessage);
  Future<void> cacheLocalMessage(Message message);
}