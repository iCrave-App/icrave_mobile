import 'dart:async';
import 'dart:io';
import 'dart:developer';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as app_msg;
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class EnhancedMessageController extends GetxController {
  late String channelId;
  final MessageService messageService = Get.find<MessageService>();
  late AgoraChatService agoraChatService;
  final TextEditingController chatController = TextEditingController();
  
  ChatConversation? _conversation;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxList<app_msg.Message> messages = <app_msg.Message>[].obs;
  final RxString typingStatus = ''.obs;
  final RxInt unreadCount = 0.obs;
  final RxBool isRecording = false.obs;
  final RxBool isEmojiVisible = false.obs;
  final RxBool isUploading = false.obs;
  final RxDouble uploadProgress = 0.0.obs;
  
  Timer? _typingDebounceTimer;
  bool _isTyping = false;
  final ImagePicker _imagePicker = ImagePicker();
  final AudioRecorder _audioRecorder = AudioRecorder();
  String? _currentRecordingPath;

  EnhancedMessageController({required this.channelId}) {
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
    } catch (e) {
      errorMessage.value = 'Failed to initialize chat: $e';
      log('Error initializing conversation: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadCachedMessages() async {
    if (_conversation == null) return;

    try {
      final cached = await messageService.getMessages(_conversation);
      if (cached != null && cached.isNotEmpty) {
        messages.assignAll(cached);
      }
    } catch (e) {
      log('Error loading messages: $e');
    }
  }

  void _setupHandlers() {
    AgoraChatService.client.chatManager.addEventHandler(
      channelId,
      ChatEventHandler(
        onMessagesReceived: _handleNewMessages,
        onCmdMessagesReceived: _handleTypingEvents,
      ),
    );

    AgoraChatService.client.chatManager.addMessageEvent(
      channelId,
      ChatMessageEvent(
        onSuccess: (msgId, msg) => _updateMessageStatus(msgId, true),
        onError: (msgId, msg, error) => _updateMessageStatus(msgId, false),
        onProgress: (msgId, progress) => uploadProgress.value = progress / 100,
      ),
    );
  }

  void _handleNewMessages(List<ChatMessage> msgs) {
    final currentUserId = AgoraChatService.client.currentUserId;
    final filtered = msgs.where((m) => m.to == currentUserId).toList();
    
    for (final msg in filtered) {
      final converted = _convertMessage(msg);
      _upsertMessage(converted);
    }

    if (filtered.isNotEmpty) {
      unreadCount.value += filtered.length;
      _conversation?.markAllMessagesAsRead().then((_) {
        unreadCount.value = 0;
      });
    }
  }

  void _handleTypingEvents(List<ChatMessage> cmdMessages) {
    final typingMessage = cmdMessages.firstWhereOrNull((m) {
      final body = m.body;
      if (body is ChatCmdMessageBody) {
        return body.action == 'typing_start' || body.action == 'typing_end';
      }
      return false;
    });

    if (typingMessage != null) {
      final body = typingMessage.body as ChatCmdMessageBody;
      if (body.action == 'typing_start') {
        typingStatus.value = '${typingMessage.from} is typing...';
        Timer(const Duration(seconds: 3), () {
          if (typingStatus.value.contains(typingMessage.from ?? '')) {
            typingStatus.value = '';
          }
        });
      } else if (body.action == 'typing_end') {
        typingStatus.value = '';
      }
    }
  }

  app_msg.Message _convertMessage(ChatMessage msg) {
    final body = msg.body;
    String? text;
    String? audioPath;
    String? imagePath;
    String? filePath;

    if (body is ChatTextMessageBody) {
      text = body.content;
    } else if (body is ChatVoiceMessageBody) {
      audioPath = body.localPath ?? body.remotePath;
    } else if (body is ChatImageMessageBody) {
      imagePath = body.localPath ?? body.remotePath;
    } else if (body is ChatFileMessageBody) {
      filePath = body.localPath ?? body.remotePath;
    }

    return app_msg.Message(
      id: msg.msgId,
      senderId: msg.from ?? '',
      receiverId: msg.to ?? '',
      channelId: msg.conversationId ?? '',
      text: text,
      audioPath: audioPath,
      type: _mapMessageType(msg.body.type),
      direction: msg.direction == MessageDirection.SEND
          ? app_msg.MessageDirection.SEND
          : app_msg.MessageDirection.RECEIVE,
      status: _mapStatus(msg.status),
      timestamp: DateTime.fromMillisecondsSinceEpoch(
          msg.serverTime ?? DateTime.now().millisecondsSinceEpoch),
      body: msg.body.toJson(),
    );
  }

  app_msg.MessageType _mapMessageType(MessageType msgType) {
    switch (msgType) {
      case MessageType.TXT:
        return app_msg.MessageType.TXT;
      case MessageType.IMAGE:
        return app_msg.MessageType.IMAGE;
      case MessageType.VOICE:
        return app_msg.MessageType.VOICE;
      case MessageType.FILE:
        return app_msg.MessageType.FILE;
      case MessageType.VIDEO:
        return app_msg.MessageType.VIDEO;
      default:
        return app_msg.MessageType.TXT;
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

  bool _upsertMessage(app_msg.Message message) {
    final index = messages.indexWhere((m) => m.id == message.id);
    if (index != -1) {
      messages[index] = message;
      return false;
    }
    messages.insert(0, message);
    return true;
  }

  void _updateMessageStatus(String msgId, bool success) {
    final index = messages.indexWhere((m) => m.id == msgId);
    if (index != -1) {
      messages[index] = messages[index].copyWith(
        status: success
            ? app_msg.MessageStatus.SUCCESS
            : app_msg.MessageStatus.FAIL,
      );
    }
  }

  // Enhanced message sending with proper file handling
  Future<void> sendMessage({
    required String content,
    app_msg.MessageType type = app_msg.MessageType.TXT,
    File? file,
    Map<String, dynamic>? ext,
  }) async {
    if (_conversation == null) {
      _conversation = await agoraChatService.initConversation(channelId);
    }

    late ChatMessage chatMsg;

    switch (type) {
      case app_msg.MessageType.TXT:
        chatMsg = ChatMessage.createTxtSendMessage(
          targetId: channelId,
          content: content,
        );
        break;
      case app_msg.MessageType.IMAGE:
        if (file == null) throw Exception('Image file required');
        chatMsg = ChatMessage.createImageSendMessage(
          targetId: channelId,
          filePath: file.path,
          displayName: file.path.split('/').last,
        );
        break;
      case app_msg.MessageType.VOICE:
        if (file == null) throw Exception('Voice file required');
        chatMsg = ChatMessage.createVoiceSendMessage(
          targetId: channelId,
          filePath: file.path,
          duration: await _getAudioDuration(file.path),
        );
        break;
      case app_msg.MessageType.FILE:
        if (file == null) throw Exception('File required');
        chatMsg = ChatMessage.createFileSendMessage(
          targetId: channelId,
          filePath: file.path,
          displayName: file.path.split('/').last,
        );
        break;
      default:
        throw UnsupportedError('Unsupported message type: $type');
    }

    if (ext != null) chatMsg.attributes = ext;

    final appMessage = app_msg.Message(
      id: chatMsg.msgId,
      senderId: AgoraChatService.client.currentUserId ?? '',
      receiverId: channelId,
      channelId: channelId,
      text: content.isNotEmpty ? content : null,
      type: type,
      status: app_msg.MessageStatus.PROGRESS,
      direction: app_msg.MessageDirection.SEND,
      file: file,
      timestamp: DateTime.now(),
    );

    _upsertMessage(appMessage);

    try {
      await agoraChatService.sendMessage(chatMsg);
    } catch (e) {
      _updateMessageStatus(appMessage.id, false);
      log('Failed to send message: $e');
    }
  }

  // Voice recording functionality
  Future<void> startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getTemporaryDirectory();
        _currentRecordingPath = '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        
        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc),
          path: _currentRecordingPath!,
        );
        isRecording.value = true;
      }
    } catch (e) {
      log('Error starting recording: $e');
    }
  }

  Future<void> stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      isRecording.value = false;
      
      if (path != null && File(path).existsSync()) {
        await sendMessage(
          content: '',
          type: app_msg.MessageType.VOICE,
          file: File(path),
        );
      }
    } catch (e) {
      log('Error stopping recording: $e');
    }
  }

  Future<int> _getAudioDuration(String path) async {
    // Implement audio duration calculation
    return 0; // Placeholder
  }

  // Image picking with compression
  Future<void> pickImage(ImageSource source) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        isUploading.value = true;
        await sendMessage(
          content: '',
          type: app_msg.MessageType.IMAGE,
          file: File(pickedFile.path),
        );
        isUploading.value = false;
      }
    } catch (e) {
      isUploading.value = false;
      log('Error picking image: $e');
    }
  }

  // File picking
  Future<void> pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles();
      if (result != null && result.files.single.path != null) {
        isUploading.value = true;
        await sendMessage(
          content: '',
          type: app_msg.MessageType.FILE,
          file: File(result.files.single.path!),
        );
        isUploading.value = false;
      }
    } catch (e) {
      isUploading.value = false;
      log('Error picking file: $e');
    }
  }

  // Enhanced typing indicator
  void onTextInputChanged(String text) {
    if (!_isTyping && text.isNotEmpty) {
      _sendTypingEvent(isTyping: true);
      _isTyping = true;
    }
    
    _typingDebounceTimer?.cancel();
    _typingDebounceTimer = Timer(const Duration(seconds: 2), () {
      if (_isTyping) {
        _sendTypingEvent(isTyping: false);
        _isTyping = false;
      }
    });
  }

  void _sendTypingEvent({required bool isTyping}) {
    final cmdMessage = ChatMessage.createCmdSendMessage(
      targetId: channelId,
      action: isTyping ? 'typing_start' : 'typing_end',
      deliverOnlineOnly: true,
    );
    
    AgoraChatService.client.chatManager.sendMessage(cmdMessage).catchError((e) {
      log('Failed to send typing event: $e');
    });
  }

  @override
  void onClose() {
    AgoraChatService.client.chatManager.removeEventHandler(channelId);
    AgoraChatService.client.chatManager.removeMessageEvent(channelId);
    _typingDebounceTimer?.cancel();
    _audioRecorder.dispose();
    chatController.dispose();
    super.onClose();
  }
}