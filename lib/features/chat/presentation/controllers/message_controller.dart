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

  Future<void>_loadCachedMessages() async {
    if (_conversation != null) {
      List<ChatMessage> emMessages = await _conversation!.loadMessages();
      messages.assignAll(emMessages.map(_convertMessage).toList());
    }else{
      throw PlatformException(code: "");
    }
  }


  Future<void> loadSingleUpdatedMessages(String channelId) async {
    try {
      isLoading.value = true;

     ChatCursorResult<ChatMessage>? result = await agoraChatService.loadSingleUpdatedMessages(channelId);

      messages.assignAll(result!.data.map(_convertMessage).toList());

      // Update the cursor for further pagination if needed.
      cursor.value = result.cursor ?? '';
    } on PlatformException catch (e) {
      print('Failed to fetch updated messages: ${e.message}');
    } catch (e) {
      print('Unexpected error: $e');
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> loadGroupUpdatedMessages(String channelId) async {
    try {
      isLoading.value = true;

      ChatCursorResult<ChatMessage>? result = await agoraChatService
          .loadRoomUpdatedMessages(channelId);

      messages.assignAll(result!.data.map(_convertMessage).toList());

      cursor.value = result.cursor ?? '';
    } on PlatformException catch (e) {
      print('Failed to fetch updated messages: ${e.message}');
    } catch (e) {
      print('Unexpected error: $e');
    } finally {
      isLoading.value = false;
    }
  }


  app_msg.Message _convertMessage(ChatMessage message) {
    return app_msg.Message.fromJson(message.toJson());
  }

  void _setupHandlers() {
    AgoraChatService.client.chatManager.addEventHandler(
      channelId,
      ChatEventHandler(
        onMessagesReceived: (receivedMessages) =>
            _handleNewMessages(receivedMessages),
        onCmdMessagesReceived: (cmdMessages) =>
            _handleTypingEvents(cmdMessages),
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

  void _handleNewMessages(List<ChatMessage> receivedMessages) {
    final filtered = receivedMessages.where((m) => m.to == channelId);
    final converted = filtered.map(_convertMessage).toList();
    messages.addAll(converted);
    unreadCount.value += converted.length;
    _conversation?.markAllMessagesAsRead();
    unreadCount.value = 0;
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

  Future<void> sendMessage({
    required String content,
    app_msg.MessageType type = app_msg.MessageType.TXT,
    File? file,
    Map<String, dynamic>? ext,
  }) async {
     try {
    final sanitizedContent = _sanitizeInput(content);
    app_msg.Message message = _createMessage(
      text: sanitizedContent,
      type: type,
      file: file,
      ext: ext,
    );
    messages.insert(0, message);
    ChatMessage chatMsg = _convertToChatMessage(message);
    await agoraChatService.sendMessage(chatMsg);
    if (file != null) {
      _uploadFile(message.id, file);
    }
    }
     on ChatError catch (e) {
      print("Error sending message: ${e.description}");
     }
  }

  app_msg.Message _createMessage({
    required String text,
    required app_msg.MessageType type,
    File? file,
    Map<String, dynamic>? ext,
  }) {
    return app_msg.Message(
      id: const Uuid().v4(),
      senderId: AgoraChatService.client.currentUserId!,
      receiverId: 'CHARLES_CHARLES',
      channelId: channelId,
      text: text,
      type: type,
      status: app_msg.MessageStatus.PROGRESS,
      file: file, direction: app_msg.MessageDirection.SEND,
    );
  }

  ChatMessage _convertToChatMessage(app_msg.Message message) {
    // Convert your Message model into a ChatMessage required by Agora SDK.
    Map<String, dynamic> json = message.toEmJson();
    return ChatMessage.fromJson(json);
  }

  String _sanitizeInput(String input) {
    return input
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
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
