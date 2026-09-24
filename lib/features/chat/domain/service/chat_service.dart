import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';

abstract class ChatService {
  fetchRtmToken();
  fetchRtcToken(String receiverId);
  notifyDirectMessage(String recipientId, String message);
}