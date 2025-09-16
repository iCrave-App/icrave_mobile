import 'package:get/get.dart';
import 'dart:async';
import 'dart:io';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as app_msg;

import 'package:icrave_mobile/features/chat/domain/repository/message_repository.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

// controllers/conversation_controller.dart

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

class GroupConversationController extends GetxController {
  late String channelId;
  late String groupId;

  final MessageService messageService = Get.find<MessageService>();
  late AgoraChatService agoraChatService;
  final TextEditingController chatController = TextEditingController();
  ChatConversation? _conversation;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxList<app_msg.Message> messages = <app_msg.Message>[].obs;
  final RxString typingStatus = ''.obs;
  final RxInt unreadCount = 0.obs;
  Timer? _typingDebounceTimer;
  bool _isTyping = false;
  final ImagePicker _imagePicker = ImagePicker();
  final RxBool isRecording = false.obs;
  String? _audioPath;

  var cursor = ''.obs;

    UserData userData = Get.find<UserData>();

  // THE CHANNEL ID IS THE SAME AS THE AGORA USERNAME FROM THE POTENTIAL MATCH PROFILE

  GroupConversationController({required this.channelId, required this.groupId}) {
    agoraChatService = Get.find<AgoraChatService>();
  }

  @override
  void onInit() {
    super.onInit();
    _initConversation();
    _setupHandlers();
  }

  Future<void> _initConversation() async {
    try {
      isLoading.value = true;

      _conversation =
          await agoraChatService.initChatRoomConversation(groupId,);
          print("DEBUG >>> Agora conversation ID: ${_conversation?.id}");
print("DEBUG >>> Conversation type: ${_conversation?.type}");


      if (_conversation == null) {
        errorMessage.value = "Failed to join or create chat room.";
        return; // stop here, don’t call methods on null
      }

      await _conversation!.markAllMessagesAsRead();
      await _loadCachedMessages();
      unreadCount.value = await _conversation!.unreadCount() ?? 0;
    } catch (e) {
      errorMessage.value = "Unexpected error: $e";
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadCachedMessages() async {
    if (_conversation == null) {
      print("🚫 No conversation found. Cannot load messages.");
      return;
    }

    try {
      print("📩 Attempting to load cached messages...");
      print("Conversation ID: ${_conversation!.id}");

      final messagesFromServer = await _conversation!.loadMessages(
  startMsgId: messages.isEmpty ? '' : messages.first.id,
  loadCount: 30,
  direction: ChatSearchDirection.Up,
);

      print(
          "✅ Successfully fetched ${messagesFromServer.length} messages from server.");
      for (var msg in messagesFromServer) {
        print(
            "🔹 ChatMessage | From: ${msg.from}, To: ${msg.to}, ID: ${msg.msgId}, Time: ${msg.serverTime}, Body: ${msg.body.toJson()}");
      }

      final converted = messagesFromServer
          .map((e) {
            print("📦 Converting ChatMessage to app_msg.Message: ${e.msgId}");
            return _convertMessage(e);
          })
          .toList()
          .reversed
          .toList();

      print(
          "🧹 Assigning ${converted.length} converted messages to observable list.");
      messages.assignAll(converted);
    } catch (e, stacktrace) {
      print("⚠️ Error loading messages: $e");
      print("🔍 Stacktrace:\n$stacktrace");
    }
  }

  app_msg.Message _convertMessage(ChatMessage msg) {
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
      type: _mapMessageType(
          msg.body.type), // You can enhance this to support others
      direction: msg.direction == MessageDirection.SEND
          ? app_msg.MessageDirection.SEND
          : app_msg.MessageDirection.RECEIVE,
    //  chatType: _mapChatType(msg.chatType),
      status: _mapStatus(msg.status),
      hasRead: msg.hasRead ?? false,
      hasDeliverAck: msg.hasDeliverAck ?? false,
      needGroupAck: msg.needGroupAck ?? false,
      isChatThreadMessage: msg.isChatThreadMessage ?? false,
      onlineState: true,
      deliverOnlineOnly: msg.deliverOnlineOnly ?? false,
      isContentReplaced: msg.isContentReplaced ?? false,
      body: msg.body.toJson() ?? {},
      timestamp: DateTime.fromMillisecondsSinceEpoch(
          msg.serverTime ?? DateTime.now().millisecondsSinceEpoch),
    );

    print("✅ Converted app_msg.Message: ${message.toJson()}");
    return message;
  }

  app_msg.MessageType _mapMessageType(MessageType msgType) {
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
        return app_msg.MessageType.TXT; // safe default
    }
  }

  app_msg.ChatType _mapChatType(ChatType chatType) {
    switch (chatType) {
      case ChatType.ChatRoom:
        return app_msg.ChatType.ChatRoom;

      case ChatType.GroupChat:
        return app_msg.ChatType.GroupChat;

      default:
        return app_msg.ChatType.Chat;
    }
  }

  app_msg.MessageStatus _mapStatus(MessageStatus status) {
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

  void _setupHandlers() {
    final handlerKey = 'conv_events_$channelId';
    AgoraChatService.client.chatManager.addEventHandler(
      handlerKey,
      ChatEventHandler(onMessagesReceived: (receivedMessages) {
        print(
            "🎯 onMessagesReceived fired with ${receivedMessages.length} messages!");
        _handleNewMessages(receivedMessages);
      }, onCmdMessagesReceived: (cmdMessages) {
        print("📝 Received CMD messages: $cmdMessages");
        _handleTypingEvents(cmdMessages);
      }),
    );

    AgoraChatService.client.chatManager.addMessageEvent(
      handlerKey,
      ChatMessageEvent(
        onSuccess: (msgId, msg) => _updateMessageStatus(msgId, true),
        onError: (msgId, msg, error) => _updateMessageStatus(msgId, false),
        onProgress: (msgId, progress) =>
            print("Message upload progress: $progress"),
      ),
    );

    AgoraChatService.client.chatRoomManager.addEventHandler(
      handlerKey,
      ChatRoomEventHandler(),
    );
  }

  void _handleNewMessages(List<ChatMessage> msgs) {
    print("📥 _handleNewMessages triggered with ${msgs.length} messages");

    for (var msg in msgs) {
      print("🔍 Message:");
      print("   🔸 From: ${msg.from}");
      print("   🔸 To: ${msg.to}");
      print("   🔸 ConversationId: ${msg.conversationId}");
      print("   🔸 ChatType: ${msg.chatType}");
      print("   🔸 Body: ${msg.body}");
      print("   🔸 IsCmd: ${msg.body.runtimeType == ChatCmdMessageBody}");
      print("   🔸 MessageId: ${msg.msgId}");
      print("   🔸 Direction: ${msg.direction}");
    }

    final filtered = msgs.where((m) => m.to == channelId).toList();
    print("✅ Filtered ${filtered.length} message(s) directed to current user");

    final converted = filtered.map(_convertMessage).toList();
    print("📦 Converted ${converted.length} messages to app_msg.Message");

    messages.insertAll(0, converted);
    print("🧩 Added messages to UI state. Total now: ${messages.length}");

    unreadCount.value += converted.length;
    print("📈 Updated unread count to ${unreadCount.value}");

    _conversation?.markAllMessagesAsRead().then((_) {
      print("📨 All messages marked as read in conversation");
      unreadCount.value = 0;
      print("🔄 Reset unread count to 0");
    }).catchError((e) {
      print("❌ Failed to mark messages as read: $e");
    });
  }

  void _handleTypingEvents(List<ChatMessage> cmdMessages) {
    final typingMessage = cmdMessages.firstWhereOrNull((m) {
      final body = m.body;
      if (body is ChatCmdMessageBody) {
        return body.action == 'typing';
      }
      return false;
    });
    if (typingMessage != null) {
      typingStatus.value = '${typingMessage.from} is typing...';
      debounce(typingStatus, (_) => typingStatus.value = '',
          time: const Duration(seconds: 3));
    }
  }

  void _updateMessageStatus(String msgId, bool success) {
    int index = messages.indexWhere((m) => m.id == msgId);
    if (index != -1) {
      messages[index] = messages[index].copyWith(
        status: success
            ? app_msg.MessageStatus.SUCCESS
            : app_msg.MessageStatus.FAIL,
        timestamp: DateTime.now(),
      );
    }
  }

  Future<void> loadMoreMessages() async {
    if (_conversation == null || messages.isEmpty) return;

    final oldestMsgId = messages.first.id;

    final olderMessages = await _conversation!.loadMessages(
      startMsgId: oldestMsgId,
      loadCount: 20,
      direction: ChatSearchDirection.Up,
    );

    final olderConverted =
        olderMessages.map(_convertMessage).toList().reversed.toList();
    messages.insertAll(0, olderConverted);
  }

  String _sanitizeInput(String input) {
    return input
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  ////
Future<void> sendMessage({
  required String content,
  app_msg.MessageType type = app_msg.MessageType.TXT,
  File? file,
  Map<String, dynamic>? ext,
}) async {
  try {
    final sanitized = _sanitizeInput(content);
    late ChatMessage chatMsg;

    switch (type) {
      case app_msg.MessageType.TXT:
        print("Sending text to room: $channelId");
        print("Sending text to room: $channelId");
        print("Sending text to room: $channelId");
        print("Sending text to room: $groupId");
        print("Sending text to room: $channelId");
        print("Sending text to room: $channelId");
        chatMsg = ChatMessage.createTxtSendMessage(
          targetId: groupId,
          content: sanitized,
          chatType: ChatType.ChatRoom, // ✅ IMPORTANT
        );
        break;

      case app_msg.MessageType.IMAGE:
        if (file == null) throw Exception("Image file required");
        chatMsg = ChatMessage.createImageSendMessage(
          targetId: channelId,
          filePath: file.path,
          displayName: file.path.split('/').last,
          chatType: ChatType.ChatRoom, // ✅ IMPORTANT
        );
        break;

      default:
        throw UnsupportedError("Unsupported message type: $type");
    }

    if (ext != null) chatMsg.attributes = ext;

    final appMessage = app_msg.Message(
      id: chatMsg.msgId,
      senderId: AgoraChatService.client.currentUserId ?? "",
      receiverId: channelId,
      channelId: channelId,
      text: sanitized,
      type: type,
      status: app_msg.MessageStatus.PROGRESS,
      direction: app_msg.MessageDirection.SEND,
      file: file,
      timestamp: DateTime.now(),
    );

    messages.insert(0, appMessage);

    // Send to Agora
    await agoraChatService.sendMessage(chatMsg).catchError((e) {
      print("Agora SendMessage Error: ${e.code} - ${e.description}");
    });

    // Listen for message errors
    ChatClient.getInstance.chatManager.addMessageEvent(
      "sendMessageHandler",
      ChatMessageEvent(
        onError: (String handlerId, ChatMessage msg, ChatError error) {
          print(
            "Failed to send message -> Handler: $handlerId, MsgID: ${msg.msgId}, Code: ${error.code}, Desc: ${error.description}",
          );
        },
      ),
    );
  } on ChatError catch (e) {
    print("Error sending message: ${e.code} - ${e.description}");
  } catch (e) {
    print("Unexpected error in sendMessage: $e");
  }
}



  void onTextInputChanged(String text) {
    if (!_isTyping && text.isNotEmpty) {
      _sendTypingEvent(isTyping: true);
      _isTyping = true;
    }
    _typingDebounceTimer?.cancel();
    _typingDebounceTimer = Timer(const Duration(seconds: 3), () {
      if (_isTyping) {
        _sendTypingEvent(isTyping: false);
        _isTyping = false;
      }
    });
  }

  void _sendTypingEvent({required bool isTyping}) {
    ChatMessage cmdMessage = ChatMessage.createCmdSendMessage(
      targetId: channelId,
      action: isTyping ? 'typing_start' : 'typing_end',
      deliverOnlineOnly: true,
    );
    AgoraChatService.client.chatManager.sendMessage(cmdMessage).catchError((e) {
      print('Failed to send typing event: $e');
    });
  }

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await _imagePicker.pickImage(source: source);
    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);
      await sendMessage(
          content: '', type: app_msg.MessageType.IMAGE, file: imageFile);
    }
  }

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      File file = File(result.files.single.path!);
      await sendMessage(
          content: '', type: app_msg.MessageType.FILE, file: file);
    }
  }

  void showEmojiPicker(TextEditingController controller) {
    showModalBottomSheet(
      context: Get.context!,
      builder: (ctx) => SizedBox(
        height: 250,
        child: EmojiPicker(
          onEmojiSelected: (category, emoji) {
            final newText = controller.text + emoji.emoji;
            controller.text = newText;
            onTextInputChanged(newText);
          },
        ),
      ),
    );
  }

  Future<void> toggleRecording() async {
    if (isRecording.value) {
      // Stop recording logic (e.g., using a recorder package)
      isRecording.value = false;
    } else {
      // Start recording logic
      isRecording.value = true;
    }
  }

  void _uploadFile(String messageId, File file) {
    // Implement your file upload logic here.
    print("Uploading file for message: $messageId");
  }

  @override
  void onClose() {
    final key = 'conv_events_$channelId';
    AgoraChatService.client.chatManager.removeEventHandler(key);
    AgoraChatService.client.chatManager.removeMessageEvent(key);
    AgoraChatService.client.chatRoomManager.removeEventHandler(key);
    _typingDebounceTimer?.cancel();
    chatController.dispose();
    super.onClose();
  }
}
