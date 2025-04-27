import 'dart:async';
import 'dart:io';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as app_msg;
import 'package:icrave_mobile/features/chat/domain/repository/message_repository.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/utils/utils.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

// controllers/conversation_controller.dart

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

class ConversationController extends GetxController {
  late String channelId;

  final MessageService messageService = Get.find<MessageService>();
  late AgoraChatService agoraChatService ;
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


  // THE CHANNEL ID IS THE SAME AS THE AGORA USERNAME FROM THE POTENTIAL MATCH PROFILE

  ConversationController({required this.channelId}){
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
      _conversation = await agoraChatService.initConversation(channelId);
      if (_conversation != null) {
        await _conversation!.markAllMessagesAsRead();
        await _loadCachedMessages();
        unreadCount.value = await _conversation!.unreadCount() ?? 0;
      }
    } on PlatformException catch (e) {
      errorMessage.value = 'Failed to initialize chat: ${e.message}';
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
        startMsgId: "", // Fetch from most recent
        loadCount: 30,
        direction: ChatSearchDirection.Up, // Load older
      );

      print("✅ Successfully fetched ${messagesFromServer.length} messages from server.");
      for (var msg in messagesFromServer) {
        print("🔹 ChatMessage | From: ${msg.from}, To: ${msg.to}, ID: ${msg.msgId}, Time: ${msg.serverTime}, Body: ${msg.body.toJson()}");
      }

      final converted = messagesFromServer.map((e) {
        print("📦 Converting ChatMessage to app_msg.Message: ${e.msgId}");
        return convertMessage(e);
      }).toList().reversed.toList();

      print("🧹 Assigning ${converted.length} converted messages to observable list.");
      messages.assignAll(converted);
    } catch (e, stacktrace) {
      print("⚠️ Error loading messages: $e");
      print("🔍 Stacktrace:\n$stacktrace");
    }
  }


  void _setupHandlers() {
    AgoraChatService.client.chatManager.addEventHandler(
      channelId,
      ChatEventHandler(
        onMessagesReceived: (receivedMessages) {
          print("🎯 onMessagesReceived fired with ${receivedMessages.length} messages!");
          _handleNewMessages(receivedMessages);
        },
        onCmdMessagesReceived: (cmdMessages) {
            print("📝 Received CMD messages: $cmdMessages");
            _handleTypingEvents(cmdMessages);
        }
      ),
    );

    AgoraChatService.client.chatManager.addMessageEvent(
      channelId,
      ChatMessageEvent(
        onSuccess: (msgId, msg) => _updateMessageStatus(msgId, true),
        onError: (msgId, msg, error) => _updateMessageStatus(msgId, false),
        onProgress: (msgId, progress) =>
            print("Message upload progress: $progress"),
      ),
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

    final currentUserId = AgoraChatService.client.currentUserId;
    print("👤 Current User ID: $currentUserId");

    final filtered = msgs.where((m) => m.to == currentUserId).toList();
    print("✅ Filtered ${filtered.length} message(s) directed to current user");

    final converted = filtered.map(convertMessage).toList();
    print("📦 Converted ${converted.length} messages to app_msg.Message");

    messages.insertAll(0,converted);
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


    final olderConverted = olderMessages.map(convertMessage).toList().reversed.toList();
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


   // try {
      final sanitizedContent = _sanitizeInput(content);

      // 1. Create Agora message based on type
      late ChatMessage chatMsg;

      switch (type) {
        case app_msg.MessageType.TXT:
          chatMsg = ChatMessage.createTxtSendMessage(
            targetId: channelId,
            content: sanitizedContent,
          );
          break;

        case app_msg.MessageType.IMAGE:
          if (file == null) throw Exception("Image file required");
          chatMsg = ChatMessage.createImageSendMessage(
            targetId: channelId,
            filePath: file.path,
            displayName: file.path.split('/').last,
          );
          break;

        case app_msg.MessageType.FILE:
          if (file == null) throw Exception("File required");
          chatMsg = ChatMessage.createFileSendMessage(
            targetId: channelId,
            filePath: file.path,
            displayName: file.path.split('/').last,
          );
          break;

        case app_msg.MessageType.VIDEO:
          if (file == null) throw Exception("File required");
          chatMsg = ChatMessage.createVideoSendMessage(
            targetId: channelId,
            filePath: file.path,
            displayName: file.path.split('/').last,
          );
          break;

        default:
          throw UnsupportedError("Unsupported message type: $type");
      }

      // Optional: attach attributes if provided
      if (ext != null) {
        chatMsg.attributes = ext;
      }


      // 2. Create your app message from Agora message's generated ID
      final appMessage = app_msg.Message(
        id: chatMsg.msgId,
        senderId: AgoraChatService.client.currentUserId!,
        receiverId: channelId, //emulator
        channelId: channelId,
        text: sanitizedContent,
        type: type,
        status: app_msg.MessageStatus.PROGRESS,
        direction: app_msg.MessageDirection.SEND,
        file: file,
      );

      messages.insert(0, appMessage);
      await agoraChatService.sendMessage(chatMsg);

      /*
    } on ChatError catch (e) {
      print("Error sending message: ${e.description}");
    } catch (e) {
      print("Unexpected error in sendMessage: $e");
    }

       */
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
    AgoraChatService.client.chatManager.removeEventHandler(channelId);
    AgoraChatService.client.chatManager.removeMessageEvent(channelId);
    chatController.dispose();
    super.onClose();
  }
}
