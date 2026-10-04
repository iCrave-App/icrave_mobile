import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:collection/collection.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:icrave_mobile/features/chat/data/message.dart' as app_msg;
import 'package:icrave_mobile/features/chat/domain/repository/message_repository.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/chat_controlller.dart';
import 'package:icrave_mobile/features/chat/presentation/utils/utils.dart';
import 'package:icrave_mobile/features/chat/presentation/widgets/propose_date_sheet.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

// controllers/conversation_controller.dart

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

class ConversationController extends GetxController {
  late String channelId;

  final MessageService messageService = Get.find<MessageService>();
  late AgoraChatService agoraChatService;
  final TextEditingController chatController = TextEditingController();
  ChatConversation? _conversation;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxList<app_msg.Message> messages = <app_msg.Message>[].obs;
  final RxString typingStatus = ''.obs;
  final RxBool isOtherUserTyping = false.obs;
  final RxBool isUserOnline = false.obs;
  final RxString lastSeenTime = ''.obs;
  final RxInt unreadCount = 0.obs;
  Timer? _typingDebounceTimer;
  Timer? _typingTimeoutTimer;
  Timer? _presenceTimer;
  bool _isTyping = false;
  final ImagePicker _imagePicker = ImagePicker();
  final RxBool isRecording = false.obs;
  final RxBool isEmojiVisible = false.obs;
  final RxBool isBlockedByMe = false.obs;
  final RxInt recordingDuration = 0.obs;
  String? _audioPath;
  Timer? _recordingTimer;
  final AudioRecorder _audioRecorder = AudioRecorder();
  var cursor = ''.obs;

  // THE CHANNEL ID IS THE SAME AS THE AGORA USERNAME FROM THE POTENTIAL MATCH PROFILE
  String? recipientUserId;

  ConversationController({required this.channelId, this.recipientUserId}) {
    if (Get.isRegistered<AgoraChatService>()) {
      agoraChatService = Get.find<AgoraChatService>();
    } else {
      agoraChatService = Get.put(AgoraChatService(), permanent: true);
    }
  }

  String _dedupeKey(app_msg.Message message) {
    final localId = message.body['localId'];
    if (localId is String && localId.isNotEmpty) {
      return 'local:$localId';
    }

    final direction = message.direction.name;
    final type = message.type;
    final body = message.body;

    String? _firstNonEmpty(List<dynamic> values) {
      for (final value in values) {
        if (value is String && value.isNotEmpty) {
          return value;
        }
      }
      return null;
    }

    switch (type) {
      case app_msg.MessageType.FILE:
      case app_msg.MessageType.IMAGE:
      case app_msg.MessageType.VIDEO:
        final localPath = _firstNonEmpty([body['localPath']]);
        if (localPath != null) {
          return 'media-local:$direction:$localPath';
        }
        final remotePath = _firstNonEmpty([
          body['remotePath'],
          body['remoteUrl'],
          body['thumbnailRemotePath'],
        ]);
        if (remotePath != null) {
          return 'media-remote:$direction:$remotePath';
        }
        final displayName = _firstNonEmpty([body['displayName']]);
        if (displayName != null) {
          return 'media-name:$direction:$displayName';
        }
        break;
      case app_msg.MessageType.VOICE:
        final localPath =
            _firstNonEmpty([body['localPath'], message.audioPath]);
        if (localPath != null) {
          return 'voice-local:$direction:$localPath';
        }
        final remotePath = _firstNonEmpty([
          body['remotePath'],
          body['remoteUrl'],
        ]);
        if (remotePath != null) {
          return 'voice-remote:$direction:$remotePath';
        }
        break;
      case app_msg.MessageType.TXT:
      case app_msg.MessageType.CMD:
      case app_msg.MessageType.LOCATION:
      case app_msg.MessageType.CUSTOM:
      case app_msg.MessageType.COMBINE:
        final text = message.text?.trim();
        if (text != null && text.isNotEmpty) {
          return 'txt:$direction:$text';
        }
        break;
    }

    return 'id:${message.id}';
  }

  int _messagePriority(app_msg.Message message) {
    switch (message.status) {
      case app_msg.MessageStatus.SUCCESS:
        return 4;
      case app_msg.MessageStatus.PROGRESS:
        return 3;
      case app_msg.MessageStatus.CREATE:
        return 2;
      case app_msg.MessageStatus.FAIL:
        return 1;
    }
  }

  app_msg.Message _selectPreferredMessage(
      app_msg.Message current, app_msg.Message incoming) {
    final currentPriority = _messagePriority(current);
    final incomingPriority = _messagePriority(incoming);
    if (incomingPriority > currentPriority) {
      return incoming;
    }
    if (incomingPriority < currentPriority) {
      return current;
    }
    if (incoming.timestamp.isAfter(current.timestamp)) {
      return incoming;
    }
    return current;
  }

  bool _upsertMessage(app_msg.Message message, {bool prepend = true}) {
    final key = _dedupeKey(message);
    final index = messages.indexWhere((m) => _dedupeKey(m) == key);
    if (index != -1) {
      messages[index] = _selectPreferredMessage(messages[index], message);
      return false;
    }

    if (prepend) {
      messages.insert(0, message);
    } else {
      messages.add(message);
    }
    return true;
  }

  List<app_msg.Message> _dedupeMessages(List<app_msg.Message> input) {
    final Map<String, app_msg.Message> deduped = {};
    for (final message in input) {
      final key = _dedupeKey(message);
      final existing = deduped[key];
      if (existing == null) {
        deduped[key] = message;
      } else {
        deduped[key] = _selectPreferredMessage(existing, message);
      }
    }
    final result = deduped.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return result;
  }

  static const _blockedUsersKey = 'blocked_users';
  static const _reportedUsersKey = 'reported_users';

  final RxBool isReportedByMe = false.obs;

  static Future<void> persistBlock(String agoraUsername) async {
    final prefs = await SharedPreferences.getInstance();
    final blocked = prefs.getStringList(_blockedUsersKey) ?? [];
    if (!blocked.contains(agoraUsername)) {
      blocked.add(agoraUsername);
      await prefs.setStringList(_blockedUsersKey, blocked);
    }
  }

  static Future<void> persistReport(String agoraUsername) async {
    final prefs = await SharedPreferences.getInstance();
    final reported = prefs.getStringList(_reportedUsersKey) ?? [];
    if (!reported.contains(agoraUsername)) {
      reported.add(agoraUsername);
      await prefs.setStringList(_reportedUsersKey, reported);
    }
  }

  Future<void> _loadBlockState() async {
    final prefs = await SharedPreferences.getInstance();
    final blocked = prefs.getStringList(_blockedUsersKey) ?? [];
    if (blocked.contains(channelId)) {
      isBlockedByMe.value = true;
    }
    final reported = prefs.getStringList(_reportedUsersKey) ?? [];
    if (reported.contains(channelId)) {
      isReportedByMe.value = true;
    }
  }

  @override
  void onInit() {
    super.onInit();
    _loadBlockState();
    _initConversation();
    _setupHandlers();
    _startPresenceTracking();
  }

  Future<void> _initConversation() async {
    if (channelId.trim().isEmpty) {
      isLoading.value = false;
      print('🚫 Cannot init conversation with empty channelId.');
      return;
    }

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

  void updateChannelId(String newChannelId) {
    if (newChannelId.trim().isNotEmpty && channelId != newChannelId) {
      channelId = newChannelId;
      _initConversation();
    }
  }

  Future<void> _loadCachedMessages() async {
    if (_conversation == null) {
      print('🚫 No conversation found. Cannot load messages.');
      return;
    }

    try {
      await agoraChatService.ensureLoggedInFromStorage();

      final cached = await messageService.getMessages(_conversation);
      if (cached != null && cached.isNotEmpty) {
        messages.assignAll(_dedupeMessages(cached));
      } else {
        // If local SQLite cache is empty (e.g. after reinstalling), fetch cloud history from Agora Chat Server
        try {
          final serverResult = await AgoraChatService.client.chatManager.fetchHistoryMessagesByOption(
            channelId,
            _conversation!.type,
            pageSize: 50,
          );
          if (serverResult.data.isNotEmpty) {
            final converted = serverResult.data.map(convertMessage).toList();
            messages.assignAll(_dedupeMessages(converted));
          } else {
            messages.clear();
          }
        } catch (_) {
          messages.clear();
        }
      }
    } catch (e, stacktrace) {
      print('⚠️ Error loading messages: $e');
      print('🔍 Stacktrace:\n$stacktrace');
    }
  }

  void _setupHandlers() {
    AgoraChatService.client.chatManager.addEventHandler(
      channelId,
      ChatEventHandler(
        onMessagesReceived: (receivedMessages) {
          print(
              "🎯 onMessagesReceived fired with ${receivedMessages.length} messages!");
          _handleNewMessages(receivedMessages);
        }, 
        onCmdMessagesReceived: (cmdMessages) {
          print("📝 Received CMD messages: $cmdMessages");
          _handleTypingEvents(cmdMessages);
          _handlePresenceEvents(cmdMessages);
        },
        onMessagesDelivered: (deliveredMessages) {
          print("📦 Messages delivered: $deliveredMessages");
          for (final msg in deliveredMessages) {
            _updateMessageDeliveryStatus(msg.msgId, true);
          }
        },
        onMessagesRead: (readMessages) {
          print("👀 Messages read: $readMessages");
          for (final msg in readMessages) {
            _updateMessageReadStatus(msg.msgId, true);
          }
        },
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

    final filtered = msgs.where((m) {
      if (m.direction == MessageDirection.RECEIVE) {
        return true;
      }
      if (m.conversationId == channelId) {
        return true;
      }
      return currentUserId != null && m.to == currentUserId;
    }).toList();
    print("✅ Filtered ${filtered.length} message(s) for this chat");

    final converted = filtered.map(convertMessage).toList();
    print("📦 Converted ${converted.length} messages to app_msg.Message");

    app_msg.Message? latestUpdated;
    int newlyInserted = 0;
    for (final message in converted.reversed) {
      final inserted = _upsertMessage(message);
      if (inserted) {
        newlyInserted += 1;
      }
      latestUpdated = message;
    }

    // Send delivery receipts for received messages
    for (final msg in filtered) {
      _sendDeliveryReceipt(msg.msgId);
    }

    // Update online status when receiving messages
    if (newlyInserted > 0) {
      SoundService.instance.playMessageSound();
      isUserOnline.value = true;
      lastSeenTime.value = '';
      // Set offline after 2 minutes of no activity
      _presenceTimer?.cancel();
      _presenceTimer = Timer(const Duration(minutes: 2), () {
        isUserOnline.value = false;
        _updateLastSeen();
      });
    }

    final chatController =
        Get.isRegistered<ChatController>() ? Get.find<ChatController>() : null;
    if (chatController != null &&
        _conversation != null &&
        latestUpdated != null) {
      chatController.upsertChatThread(_conversation!,
          latestMessage: latestUpdated);
    }

    if (newlyInserted > 0) {
      print(
          "🧩 Added $newlyInserted messages to UI state. Total now: ${messages.length}");
    }

    unreadCount.value += newlyInserted;
    print("📈 Updated unread count to ${unreadCount.value}");

    _conversation?.markAllMessagesAsRead().then((_) {
      print("📨 All messages marked as read in conversation");
      unreadCount.value = 0;
      print("🔄 Reset unread count to 0");
      // Send read receipts for all messages
      for (final msg in filtered) {
        _sendReadReceipt(msg.msgId);
      }
    }).catchError((e) {
      print("❌ Failed to mark messages as read: $e");
    });
  }

  void _handleTypingEvents(List<ChatMessage> cmdMessages) {
    for (final message in cmdMessages) {
      final body = message.body;
      if (body is ChatCmdMessageBody && message.from == channelId) {
        if (body.action == 'typing_start') {
          isOtherUserTyping.value = true;
          _typingTimeoutTimer?.cancel();
          _typingTimeoutTimer = Timer(const Duration(seconds: 5), () {
            isOtherUserTyping.value = false;
          });
        } else if (body.action == 'typing_end') {
          isOtherUserTyping.value = false;
          _typingTimeoutTimer?.cancel();
        }
      }
    }
  }

  void _handlePresenceEvents(List<ChatMessage> cmdMessages) {
    for (final message in cmdMessages) {
      final body = message.body;
      if (body is ChatCmdMessageBody && message.from == channelId) {
        if (body.action == 'user_online') {
          isUserOnline.value = true;
          lastSeenTime.value = '';
        } else if (body.action == 'user_offline') {
          isUserOnline.value = false;
          _updateLastSeen();
        }
      }
    }
  }



  void _startPresenceTracking() {
    _checkUserPresence();
    _presenceTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _checkUserPresence();
    });
  }

  Future<void> _checkUserPresence() async {
    try {
      // Simplified presence check - assume offline by default
      // Real implementation would use Agora's presence API when available
      if (isUserOnline.value) {
        // Keep current status if already online
        return;
      }
      isUserOnline.value = false;
      _updateLastSeen();
    } catch (e) {
      print('Failed to check presence: $e');
      isUserOnline.value = false;
    }
  }

  void _updateLastSeen() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    
    if (now.difference(today).inHours < 24) {
      // Today
      lastSeenTime.value = 'today at ${_formatTime(now)}';
    } else if (now.difference(yesterday).inHours < 48) {
      // Yesterday
      lastSeenTime.value = 'yesterday at ${_formatTime(now)}';
    } else {
      // Older
      lastSeenTime.value = '${_formatDate(now)} at ${_formatTime(now)}';
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  String _formatDate(DateTime dateTime) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dateTime.month - 1]} ${dateTime.day}';
  }

  void _updateMessageStatus(String msgId, bool success) {
    final index = messages.indexWhere((m) =>
        m.id == msgId || (_dedupeKey(m).isNotEmpty && _dedupeKey(m) == msgId));
    if (index != -1) {
      final updated = messages[index].copyWith(
        status: success
            ? app_msg.MessageStatus.SUCCESS
            : app_msg.MessageStatus.FAIL,
        timestamp: DateTime.now(),
      );
      messages[index] = updated;
      unawaited(messageService.cacheLocalMessage(updated));
    }
  }

  Future<void> loadMoreMessages() async {
    if (_conversation == null || messages.isEmpty) return;

    await agoraChatService.ensureLoggedInFromStorage();

    final oldestMsgId = messages.first.id;

    try {
      final olderMessages = await _conversation!.loadMessages(
        startMsgId: oldestMsgId,
        loadCount: 20,
        direction: ChatSearchDirection.Up,
      );

      if (olderMessages.isEmpty) {
        return;
      }

      final olderConverted =
          olderMessages.map(convertMessage).toList().reversed.toList();

      for (final message in olderConverted.reversed) {
        _upsertMessage(message);
      }
    } catch (e) {
      print('Failed to load older messages: $e');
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
    final sanitizedContent = _sanitizeInput(content);

    if (channelId.trim().isEmpty) {
      showError('Unable to send message: recipient chat ID is not available.');
      return;
    }

    if (_conversation == null) {
      try {
        _conversation = await agoraChatService.initConversation(channelId);
      } catch (e) {
        showError('Unable to start conversation: $e');
        return;
      }
    }

    late ChatMessage chatMsg;

    switch (type) {
      case app_msg.MessageType.TXT:
        chatMsg = ChatMessage.createTxtSendMessage(
          targetId: channelId,
          content: sanitizedContent,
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
      case app_msg.MessageType.FILE:
        if (file == null) throw Exception('File required');
        chatMsg = ChatMessage.createFileSendMessage(
          targetId: channelId,
          filePath: file.path,
          displayName: file.path.split('/').last,
        );
        break;
      case app_msg.MessageType.VIDEO:
        if (file == null) throw Exception('File required');
        chatMsg = ChatMessage.createVideoSendMessage(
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
          duration: ext?['duration'] ?? 0,
        );
        break;
      default:
        throw UnsupportedError('Unsupported message type: $type');
    }

    final attributes = <String, dynamic>{};
    if (ext != null) {
      attributes.addAll(ext);
    }
    attributes['localId'] = chatMsg.msgId;
    chatMsg.attributes = attributes;

    String? senderId = AgoraChatService.client.currentUserId;
    if (senderId == null) {
      final refreshed = await agoraChatService.forceRefreshToken();
      if (refreshed) {
        await agoraChatService.ensureLoggedInFromStorage();
        senderId = AgoraChatService.client.currentUserId;
      } else {
        final loggedIn = await agoraChatService.ensureLoggedInFromStorage();
        if (loggedIn) {
          senderId = AgoraChatService.client.currentUserId;
        }
      }
    }

    if (senderId == null) {
      showError('Not connected to chat. Please try again.');
      return;
    }

    final body = <String, dynamic>{
      'localId': chatMsg.msgId,
    };
    if (ext != null) {
      body.addAll(ext);
    }
    if (file != null) {
      body['localPath'] = file.path;
      body['displayName'] = file.path.split('/').last;
    }

    final appMessage = app_msg.Message(
      id: chatMsg.msgId,
      senderId: senderId,
      receiverId: channelId,
      channelId: channelId,
      text: sanitizedContent.isNotEmpty ? sanitizedContent : null,
      type: type,
      status: app_msg.MessageStatus.PROGRESS,
      direction: app_msg.MessageDirection.SEND,
      image: type == app_msg.MessageType.IMAGE ? file : null,
      file: type != app_msg.MessageType.IMAGE && type != app_msg.MessageType.VOICE ? file : null,
      audioPath: type == app_msg.MessageType.VOICE ? file?.path : null,
      body: body,
    );

    await messageService.cacheLocalMessage(appMessage);

    _upsertMessage(appMessage);

    final chatController =
        Get.isRegistered<ChatController>() ? Get.find<ChatController>() : null;
    if (chatController != null && _conversation != null) {
      chatController.upsertChatThread(_conversation!,
          latestMessage: appMessage);
    }

    try {
      if (_conversation == null && channelId.trim().isNotEmpty) {
        _conversation = await agoraChatService.initConversation(channelId);
      }
      if (_conversation != null) {
        await messageService.sendMessage(_conversation!, chatMsg);
      } else {
        throw Exception('Chat session could not be established');
      }
      _triggerPushNotification(content);
    } on ChatError catch (e) {
      showError('Failed to send message: ${e.description}');
      _updateMessageStatus(appMessage.id, false);
    } catch (e) {
      showError('Unexpected error while sending message: $e');
      _updateMessageStatus(appMessage.id, false);
    }
  }

  Future<void> sendDateProposal({
    required String activity,
    required String venue,
    required DateTime dateTime,
    String? note,
  }) async {
    final inviteId = const Uuid().v4();
    final ext = <String, dynamic>{
      'actionType': 'date:invite',
      'inviteId': inviteId,
      'activity': activity,
      'venue': venue,
      'dateTime': dateTime.toIso8601String(),
      'note': note ?? '',
      'dateStatus': 'pending',
    };
    final content = "📅 Date Invitation: $activity at $venue!";
    await sendMessage(content: content, ext: ext);
  }

  Future<void> respondToDateInvite({
    required app_msg.Message inviteMessage,
    required bool accepted,
  }) async {
    final newStatus = accepted ? 'accepted' : 'declined';
    final index = messages.indexWhere((m) => m.id == inviteMessage.id);
    if (index != -1) {
      final updatedBody = Map<String, dynamic>.from(messages[index].body);
      updatedBody['dateStatus'] = newStatus;
      final updated = messages[index].copyWith(attributes: updatedBody);
      messages[index] = updated;
      unawaited(messageService.cacheLocalMessage(updated));
    }

    final ext = <String, dynamic>{
      'actionType': accepted ? 'date:invite:accepted' : 'date:invite:declined',
      'inviteId': inviteMessage.body['inviteId'] ?? inviteMessage.id,
      'activity': inviteMessage.body['activity'] ?? 'Date',
      'venue': inviteMessage.body['venue'] ?? '',
      'dateTime': inviteMessage.body['dateTime'] ?? '',
      'dateStatus': newStatus,
    };
    final replyContent = accepted
        ? "❤️ I've accepted your date invitation! Looking forward to it!"
        : "Sorry, I won't be able to make it to this date.";
    await sendMessage(content: replyContent, ext: ext);
  }

  void _triggerPushNotification(String content) {
    try {
      String? targetRecipientId = (recipientUserId != null && recipientUserId!.isNotEmpty)
          ? recipientUserId
          : null;

      if (targetRecipientId == null && Get.isRegistered<ChatController>()) {
        final chatCtrl = Get.find<ChatController>();
        final match = chatCtrl.findMatchByAgoraUsername(channelId);
        targetRecipientId = match?.profile.id.isNotEmpty == true
            ? match!.profile.id
            : (match?.matchUserId.isNotEmpty == true ? match!.matchUserId : match?.id);
      }

      if (targetRecipientId != null && targetRecipientId.isNotEmpty && Get.isRegistered<ChatService>()) {
        final chatService = Get.find<ChatService>();
        unawaited(chatService.notifyDirectMessage(
          targetRecipientId,
          content.isNotEmpty ? content : 'Sent you a message',
        ));
      }
    } catch (e) {
      log('Failed to trigger push notification: $e');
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

  void _sendDeliveryReceipt(String messageId) {
    try {
      // Update local message status
      _updateMessageDeliveryStatus(messageId, true);
    } catch (e) {
      print('Failed to send delivery receipt: $e');
    }
  }

  void _sendReadReceipt(String messageId) {
    try {
      // Update local message status
      _updateMessageReadStatus(messageId, true);
    } catch (e) {
      print('Failed to send read receipt: $e');
    }
  }

  void _updateMessageDeliveryStatus(String msgId, bool delivered) {
    final index = messages.indexWhere((m) => m.id == msgId);
    if (index != -1) {
      final updated = messages[index].copyWith(hasDeliverAck: delivered);
      messages[index] = updated;
    }
  }

  void _updateMessageReadStatus(String msgId, bool read) {
    final index = messages.indexWhere((m) => m.id == msgId);
    if (index != -1) {
      final updated = messages[index].copyWith(hasRead: read);
      messages[index] = updated;
    }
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
    final context = Get.context;
    if (context == null) return;
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: CraveColors.primaryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('📅', style: TextStyle(fontSize: 18)),
              ),
              title: const Text('Propose a Date 📅', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Invite them out on a real-life date or hangout'),
              onTap: () {
                Navigator.pop(context);
                final chatCtrl = Get.isRegistered<ChatController>() ? Get.find<ChatController>() : null;
                final match = chatCtrl?.findMatchByAgoraUsername(channelId);
                final recipientName = match?.profile.firstName ?? 'your match';
                ProposeDateSheet.show(
                  context,
                  recipientName: recipientName,
                  controller: this,
                  recipientUserData: match,
                  channelId: channelId,
                  recipientUserId: recipientUserId,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.attach_file),
              title: const Text('File'),
              onTap: () async {
                Navigator.pop(context);
                FilePickerResult? result = await FilePicker.platform.pickFiles();
                if (result != null && result.files.single.path != null) {
                  File file = File(result.files.single.path!);
                  await sendMessage(
                      content: '', type: app_msg.MessageType.FILE, file: file);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void showEmojiPicker(TextEditingController controller) {
    final context = Get.context;
    if (context == null) {
      return;
    }

    if (isEmojiVisible.value) {
      isEmojiVisible.value = false;
    } else {
      FocusScope.of(context).unfocus();
      isEmojiVisible.value = true;
    }
  }

  void hideEmojiPicker() {
    if (isEmojiVisible.value) {
      isEmojiVisible.value = false;
    }
  }

  Future<void> toggleRecording() async {
    if (isRecording.value) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    try {
      if (!await _audioRecorder.hasPermission()) {
        showError('Microphone permission required for voice notes');
        return;
      }

      final directory = await getTemporaryDirectory();
      final fileName = 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      _audioPath = '${directory.path}/$fileName';

      isRecording.value = true;
      recordingDuration.value = 0;

      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: _audioPath!,
      );

      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        recordingDuration.value++;
        if (recordingDuration.value >= 60) {
          _stopRecording(); // Auto-stop after 60 seconds
        }
      });

      log('Started recording to: $_audioPath');
    } catch (e) {
      showError('Failed to start recording: $e');
      isRecording.value = false;
      _recordingTimer?.cancel();
    }
  }

  Future<void> _stopRecording() async {
    try {
      _recordingTimer?.cancel();
      isRecording.value = false;

      final recordedPath = await _audioRecorder.stop();
      final finalPath = recordedPath ?? _audioPath;

      if (finalPath != null && recordingDuration.value > 0) {
        final file = File(finalPath);
        if (await file.exists() && await file.length() > 0) {
          await sendMessage(
            content: '',
            type: app_msg.MessageType.VOICE,
            file: file,
            ext: {
              'duration': recordingDuration.value,
              'localPath': file.path,
            },
          );
        }
      }

      recordingDuration.value = 0;
      _audioPath = null;
    } catch (e) {
      showError('Failed to stop recording: $e');
    }
  }

  void _uploadFile(String messageId, File file) {
    // Implement your file upload logic here.
    print("Uploading file for message: $messageId");
  }

  @override
  void onClose() {
    _typingDebounceTimer?.cancel();
    _typingTimeoutTimer?.cancel();
    _presenceTimer?.cancel();
    _recordingTimer?.cancel();
    _audioRecorder.dispose();
    AgoraChatService.client.chatManager.removeEventHandler(channelId);
    AgoraChatService.client.chatManager.removeMessageEvent(channelId);
    chatController.dispose();
    super.onClose();
  }
}
