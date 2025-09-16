import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as app_msg;



app_msg.Message convertMessage(ChatMessage msg) {
  print("🧪 Converting ChatMessage to app_msg.Message...");
  print("📨 Raw ChatMessage JSON: ${msg.toJson()}");

  final body = msg.body;

  String? text;
  if (body is ChatTextMessageBody) {
    text = body.content;
  }

  final message = app_msg.Message(
    id: msg.msgId,
    senderId: msg.from ?? '',
    receiverId: msg.to ?? '',
    channelId: msg.conversationId ?? '',
    text: text,
    type: mapMessageType(msg.body.type), // You can enhance this to support others
    direction: msg.direction == MessageDirection.SEND
        ? app_msg.MessageDirection.SEND
        : app_msg.MessageDirection.RECEIVE,
   // chatType: mapChatType(msg.chatType),
    status: mapStatus(msg.status),
    hasRead: msg.hasRead ?? false,
    hasDeliverAck: msg.hasDeliverAck ?? false,
    needGroupAck: msg.needGroupAck ?? false,
    isChatThreadMessage: msg.isChatThreadMessage ?? false,
    onlineState: true,
    deliverOnlineOnly: msg.deliverOnlineOnly ?? false,
    isContentReplaced: msg.isContentReplaced ?? false,
    body: msg.body.toJson() ?? {},
    timestamp: DateTime.fromMillisecondsSinceEpoch(msg.serverTime ?? DateTime.now().millisecondsSinceEpoch),
  );

  print("✅ Converted app_msg.Message: ${message.toJson()}");
  return message;
}

mapMessageType(MessageType msgType){

  switch (msgType) {
    case MessageType.TXT:
      return app_msg.MessageType.TXT;
    case MessageType.FILE:
      return app_msg.MessageType.FILE;
    case MessageType.IMAGE:
      return app_msg.MessageType.IMAGE;
    case MessageType.VOICE:
      return app_msg.MessageType.VOICE;
    case MessageType.LOCATION:
      return app_msg.MessageType.LOCATION;
    case MessageType.CMD:
      return app_msg.MessageType.CMD;
    case MessageType.VIDEO:
      return app_msg.MessageType.VIDEO;
    default:
      return app_msg.ChatType.Chat;
  }


}

app_msg.ChatType mapChatType(ChatType chatType) {

  switch (chatType) {

    case ChatType.ChatRoom:
      return app_msg.ChatType.ChatRoom;

    case ChatType.GroupChat:
      return app_msg.ChatType.GroupChat;


    default:
      return app_msg.ChatType.Chat;
  }
}

app_msg.MessageStatus mapStatus(MessageStatus status) {
  switch (status) {
    case MessageStatus.SUCCESS:
      return app_msg.MessageStatus.SUCCESS;
    case MessageStatus.FAIL:
      return app_msg.MessageStatus.FAIL;
    case MessageStatus.CREATE:
      return app_msg.MessageStatus.CREATE;
    default:
      return app_msg.MessageStatus.PROGRESS;
  }
}