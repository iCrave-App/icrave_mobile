import 'dart:developer';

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
  late String handlerKey;
  var cursor = ''.obs;
  bool _isInitialized = false;
  UserData userData = Get.find<UserData>();

  // THE CHANNEL ID IS THE SAME AS THE AGORA USERNAME FROM THE POTENTIAL MATCH PROFILE

  GroupConversationController(
      {required this.channelId, required this.groupId}) {
    agoraChatService = Get.find<AgoraChatService>();
    handlerKey =
        'group_conv_${groupId}_${channelId}_${DateTime.now().millisecondsSinceEpoch}';
    // handlerKey =
    //     'group_conv_${groupId}_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  void onInit() {
    super.onInit();
    // Don't make onInit async, use a separate method
    _initialize();
  }

  Future<void> _initialize() async {
    if (_isInitialized) {
      log("Controller already initialized for room: $groupId");
      return;
    }

    try {
      await _initConversation();
      _setupHandlers();
      _isInitialized = true;
    } catch (e) {
      log("Error initializing controller: $e");
      errorMessage.value = "Failed to initialize: $e";
    }
  }

  Future<void> _initConversation() async {
    log("RUNNING INIT CONVO IN GROUP");
    try {
      isLoading.value = true;

      _conversation = await agoraChatService.initChatRoomConversation(
        groupId,
      );
      log("DEBUG >>> Agora conversation ID: ${_conversation?.id}");
      log("DEBUG >>> Conversation type: ${_conversation?.type}");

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
      log("🚫 No conversation found. Cannot load messages.");
      return;
    }

    try {
      log("📩 Attempting to load cached messages...");
      log("Conversation ID: ${_conversation!.id}");

      final messagesFromServer = await _conversation!.loadMessages(
        startMsgId: messages.isEmpty ? '' : messages.first.id,
        loadCount: 30,
        direction: ChatSearchDirection.Up,
      );

      log("✅ Successfully fetched ${messagesFromServer.length} messages from server.");
      for (var msg in messagesFromServer) {
        log("🔹 ChatMessage | From: ${msg.from}, To: ${msg.to}, ID: ${msg.msgId}, Time: ${msg.serverTime}, Body: ${msg.body.toJson()}");
      }

      final converted = messagesFromServer
          .map((e) {
            log("📦 Converting ChatMessage to app_msg.Message: ${e.msgId}");
            return _convertMessage(e);
          })
          .toList()
          .reversed
          .toList();

      log("🧹 Assigning ${converted.length} converted messages to observable list.");
      messages.assignAll(converted);
    } catch (e, stacktrace) {
      log("⚠️ Error loading messages: $e");
      log("🔍 Stacktrace:\n$stacktrace");
    }
  }

  app_msg.Message _convertMessage(ChatMessage msg) {
    log("🧪 Converting ChatMessage to app_msg.Message...");
    log("📨 Raw ChatMessage JSON: ${msg.toJson()}");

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

    log("✅ Converted app_msg.Message: ${message.toJson()}");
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
    log("🔧 Setting up event handlers with key: $handlerKey");
    // final handlerKey = 'conv_events_$channelId';
    _removeHandlers();
    AgoraChatService.client.chatManager.addEventHandler(
      handlerKey,
      ChatEventHandler(onMessagesReceived: (receivedMessages) {
        log("🎯 onMessagesReceived fired with ${receivedMessages.length} messages!");
        _handleNewMessages(receivedMessages);
      }, onCmdMessagesReceived: (cmdMessages) {
        log("📝 Received CMD messages: $cmdMessages");
        _handleTypingEvents(cmdMessages);
      }),
    );

    AgoraChatService.client.chatManager.addMessageEvent(
      handlerKey,
      ChatMessageEvent(
        onSuccess: (msgId, msg) => _updateMessageStatus(msgId, true),
        onError: (msgId, msg, error) => _updateMessageStatus(msgId, false),
        onProgress: (msgId, progress) =>
            log("Message upload progress: $progress"),
      ),
    );

    AgoraChatService.client.chatRoomManager.addEventHandler(
      handlerKey,
      ChatRoomEventHandler(),
    );
  }

  void _handleNewMessages(List<ChatMessage> msgs) {
    log("📥 _handleNewMessages triggered with ${msgs.length} messages");

    for (var msg in msgs) {
      log("🔍 Message:");
      log("   🔸 From: ${msg.from}");
      log("   🔸 To: ${msg.to}");
      log("   🔸 ConversationId: ${msg.conversationId}");
      log("   🔸 ChatType: ${msg.chatType}");
      log("   🔸 Body: ${msg.body}");
      log("   🔸 IsCmd: ${msg.body.runtimeType == ChatCmdMessageBody}");
      log("   🔸 MessageId: ${msg.msgId}");
      log("   🔸 Direction: ${msg.direction}");
    }

    // final filtered = msgs.where((m) => m.to == channelId).toList();
    // log("✅ Filtered ${filtered.length} message(s) directed to current user");

    final filtered = msgs.where((m) {
      // Check if this message belongs to our chat room
      bool belongsToRoom = m.conversationId == groupId ||
          (m.chatType == ChatType.ChatRoom && m.to == groupId);

      log("🔍 Filtering message ${m.msgId}:");
      log("   📍 BelongsToRoom: $belongsToRoom (conversationId: ${m.conversationId}, groupId: $groupId)");

      return belongsToRoom;
    }).toList();

    log("✅ Filtered ${filtered.length} message(s) for group: $groupId");

    if (filtered.isEmpty) {
      log("ℹ️ No new messages for this group, ignoring");
      return;
    }

    final converted = filtered.map(_convertMessage).toList();
    log("📦 Converted ${converted.length} messages to app_msg.Message");

    messages.insertAll(0, converted);
    log("🧩 Added messages to UI state. Total now: ${messages.length}");

    unreadCount.value += converted.length;
    log("📈 Updated unread count to ${unreadCount.value}");

    Timer(const Duration(milliseconds: 500), () {
      _conversation?.markAllMessagesAsRead().then((_) {
        log("📨 All messages marked as read in conversation");
        unreadCount.value = 0;
        log("🔄 Reset unread count to 0");
      }).catchError((e) {
        log("❌ Failed to mark messages as read: $e");
      });
    });
  }

  void _handleTypingEvents(List<ChatMessage> cmdMessages) {
    final typingMessage = cmdMessages.firstWhereOrNull((m) {
      final body = m.body;
      if (body is ChatCmdMessageBody) {
        // return body.action == 'typing';
        return body.action == 'typing_start' || body.action == 'typing_end';
      }
      return false;
    });
    // if (typingMessage != null) {
    //   typingStatus.value = '${typingMessage.from} is typing...';
    //   debounce(typingStatus, (_) => typingStatus.value = '',
    //       time: const Duration(seconds: 3));
    // }
    if (typingMessage != null) {
      final body = typingMessage.body as ChatCmdMessageBody;
      if (body.action == 'typing_start') {
        typingStatus.value = '${typingMessage.from} is typing...';
        // Auto-clear typing status after 5 seconds
        Timer(const Duration(seconds: 5), () {
          if (typingStatus.value.contains(typingMessage.from ?? '')) {
            typingStatus.value = '';
          }
        });
      } else if (body.action == 'typing_end') {
        typingStatus.value = '';
      }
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
    try {
      final oldestMsgId = messages.first.id;

      final olderMessages = await _conversation!.loadMessages(
        startMsgId: oldestMsgId,
        loadCount: 20,
        direction: ChatSearchDirection.Up,
      );
      if (olderMessages.isNotEmpty) {
        final olderConverted =
            olderMessages.map(_convertMessage).toList().reversed.toList();
        messages.insertAll(0, olderConverted);
      }
    } catch (e) {
      log("❌ Error loading more messages: $e");
    }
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
          log("Sending text to room channelId: $channelId");
          log("Sending text to room groupId: $groupId");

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
        log("Agora SendMessage Error: ${e.code} - ${e.description}");
      });

      // Listen for message errors
      ChatClient.getInstance.chatManager.addMessageEvent(
        "sendMessageHandler",
        ChatMessageEvent(
          onError: (String handlerId, ChatMessage msg, ChatError error) {
            log(
              "Failed to send message -> Handler: $handlerId, MsgID: ${msg.msgId}, Code: ${error.code}, Desc: ${error.description}",
            );
          },
        ),
      );
    } on ChatError catch (e) {
      log("Error sending message: ${e.code} - ${e.description}");
    } catch (e) {
      log("Unexpected error in sendMessage: $e");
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
      log('Failed to send typing event: $e');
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
    log("Uploading file for message: $messageId");
  }

  void _removeHandlers() {
    try {
      AgoraChatService.client.chatManager.removeEventHandler(handlerKey);
      AgoraChatService.client.chatManager.removeMessageEvent(handlerKey);
      AgoraChatService.client.chatRoomManager.removeEventHandler(handlerKey);
      log("🧹 Removed existing handlers: $handlerKey");
    } catch (e) {
      log("⚠️ Error removing handlers: $e");
    }
  }

  // @override
  // void onClose() {
  //   final key = 'conv_events_$channelId';
  //   AgoraChatService.client.chatManager.removeEventHandler(key);
  //   AgoraChatService.client.chatManager.removeMessageEvent(key);
  //   AgoraChatService.client.chatRoomManager.removeEventHandler(key);
  //   _typingDebounceTimer?.cancel();
  //   chatController.dispose();
  //   super.onClose();
  // }

  @override
  void onClose() {
    log("🔚 Closing GroupConversationController");
    _removeHandlers();
    _typingDebounceTimer?.cancel();
    chatController.dispose();

    // Leave the chat room when controller is disposed
    agoraChatService.leaveChatRoom(groupId).catchError((e) {
      log("⚠️ Error leaving chat room: $e");
    });

    super.onClose();
  }
}
