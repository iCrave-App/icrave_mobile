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
import 'package:icrave_mobile/features/chat/data/message_status.dart';

import 'package:icrave_mobile/features/chat/domain/repository/message_repository.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
import 'package:icrave_mobile/features/chat/domain/service/message_service.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';
import 'package:icrave_mobile/features/rooms/data/chat_room_members_response.dart';
import 'package:collection/collection.dart';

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
  final RxMap<String, GroupMessageStatus> messageStatuses = <String, GroupMessageStatus>{}.obs;
  final RxMap<String, bool> onlineMembers = <String, bool>{}.obs;
  final RxList<ChatRoomMember> roomMembers = <ChatRoomMember>[].obs;
  final RxList<ChatRoomMember> mentionSuggestions = <ChatRoomMember>[].obs;
  final RxBool showMentions = false.obs;
  final RxString mentionQuery = ''.obs;
  Timer? _typingDebounceTimer;
  bool _isTyping = false;
  final ImagePicker _imagePicker = ImagePicker();
  final RxBool isRecording = false.obs;
  final RxInt recordingDuration = 0.obs;
  String? _audioPath;
  Timer? _recordingTimer;
  final AudioRecorder _audioRecorder = AudioRecorder();
  late String handlerKey;
  var cursor = ''.obs;
  bool _isInitialized = false;
  UserData userData = UserData.empty();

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
    if (Get.isRegistered<UserData>()) {
      userData = Get.find<UserData>();
    }
    // Don't make onInit async, use a separate method
    _initialize();
  }

  void setRoomMembers(List<ChatRoomMember> members) {
    roomMembers.assignAll(members);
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
        return; 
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

      List<ChatMessage> messagesFromServer = await _conversation!.loadMessages(
        startMsgId: messages.isEmpty ? '' : messages.first.id,
        loadCount: 30,
        direction: ChatSearchDirection.Up,
      );

      log("✅ Successfully fetched ${messagesFromServer.length} messages from local cache.");

      // If local cache is empty (e.g. fresh install or reinstall), fetch cloud history from Agora Chat Server
      if (messagesFromServer.isEmpty) {
        log("☁️ Local messages empty. Fetching cloud history from Agora Chat Server...");
        try {
          final serverResult = await AgoraChatService.client.chatManager.fetchHistoryMessagesByOption(
            groupId,
            _conversation!.type,
            pageSize: 50,
          );
          if (serverResult.data.isNotEmpty) {
            messagesFromServer = serverResult.data;
            log("☁️ Successfully fetched ${messagesFromServer.length} messages from Agora Cloud Server.");
          }
        } catch (serverErr) {
          log("⚠️ Could not fetch cloud history: $serverErr");
        }
      }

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
      
      // Cache loaded messages locally for persistence
      for (final message in converted) {
        await messageService.cacheLocalMessage(message);
      }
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

    File? imageFile;
    File? attachmentFile;
    String? audioPath;
    final bodyJson = <String, dynamic>{};
    if (msg.body.toJson() != null) {
      bodyJson.addAll(msg.body.toJson()!);
    }

    if (body is ChatImageMessageBody) {
      final localPath = body.localPath;
      if (localPath != null && localPath.isNotEmpty) {
        bodyJson.putIfAbsent('localPath', () => localPath);
        if (File(localPath).existsSync()) {
          imageFile = File(localPath);
        }
      }
      if (body.remotePath != null && body.remotePath!.isNotEmpty) {
        bodyJson.putIfAbsent('remoteUrl', () => body.remotePath);
      }
    }

    if (body is ChatFileMessageBody) {
      final localPath = body.localPath;
      if (localPath != null && localPath.isNotEmpty) {
        bodyJson.putIfAbsent('localPath', () => localPath);
        if (File(localPath).existsSync()) {
          attachmentFile = File(localPath);
        }
      }
      if (body.remotePath != null && body.remotePath!.isNotEmpty) {
        bodyJson.putIfAbsent('remoteUrl', () => body.remotePath);
      }
    }

    if (body is ChatVoiceMessageBody) {
      final localPath = body.localPath;
      if (localPath != null && localPath.isNotEmpty) {
        bodyJson.putIfAbsent('localPath', () => localPath);
        if (File(localPath).existsSync()) {
          audioPath = localPath;
        }
      }
      if (body.remotePath != null && body.remotePath!.isNotEmpty) {
        bodyJson.putIfAbsent('remoteUrl', () => body.remotePath);
        audioPath ??= body.remotePath;
      }
      bodyJson.putIfAbsent('duration', () => body.duration);
    }

    if (msg.attributes != null) {
      bodyJson.addAll(msg.attributes!);
    }

    final message = app_msg.Message(
      id: msg.msgId,
      senderId: msg.from ?? '',
      receiverId: msg.to ?? '',
      channelId: msg.conversationId ?? '',
      text: text,
      type: _mapMessageType(msg.body.type), 
      direction: msg.direction == MessageDirection.SEND
          ? app_msg.MessageDirection.SEND
          : app_msg.MessageDirection.RECEIVE,
      chatType: _mapChatType(msg.chatType),
      status: _mapStatus(msg.status),
      hasRead: msg.hasRead ?? false,
      hasDeliverAck: msg.hasDeliverAck ?? false,
      needGroupAck: msg.needGroupAck ?? false,
      isChatThreadMessage: msg.isChatThreadMessage ?? false,
      onlineState: true,
      deliverOnlineOnly: msg.deliverOnlineOnly ?? false,
      isContentReplaced: msg.isContentReplaced ?? false,
      body: bodyJson,
      image: imageFile,
      file: attachmentFile,
      audioPath: audioPath,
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
        return app_msg.MessageType.TXT; 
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
    _removeHandlers();
    AgoraChatService.client.chatManager.addEventHandler(
      handlerKey,
      ChatEventHandler(
        onMessagesReceived: (receivedMessages) {
          log("🎯 onMessagesReceived fired with ${receivedMessages.length} messages!");
          _handleNewMessages(receivedMessages);
        }, 
        onCmdMessagesReceived: (cmdMessages) {
          log("📝 Received CMD messages: $cmdMessages");
          _handleTypingEvents(cmdMessages);
        },
        onMessagesRead: (readMessages) {
          _handleReadReceipts(readMessages);
        },
        onMessagesDelivered: (deliveredMessages) {
          _handleDeliveryReceipts(deliveredMessages);
        },
      ),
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
      ChatRoomEventHandler(
        onMemberJoinedFromChatRoom: (roomId, participant,info) {
          _updateMemberOnlineStatus(participant, true);
        },

        onMemberExitedFromChatRoom: (roomId, roomName, participant)  {
            _updateMemberOnlineStatus(participant, false);},
        // onMemberJoined:  
        // (roomId, participant) {
        //   _updateMemberOnlineStatus(participant, true);
        // },
        // onMemberExited: (roomId, participant, reason) {
        //   _updateMemberOnlineStatus(participant, false);
        // },
      ),
    );
  }

  void _handleNewMessages(List<ChatMessage> msgs) async{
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
    // log(" Filtered ${filtered.length} message(s) directed to current user");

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
    
    // Cache received messages locally for persistence
    for (final message in converted) {
      await messageService.cacheLocalMessage(message);
    }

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
      
      // Update group message status
      final currentStatus = messageStatuses[msgId];
      if (currentStatus != null) {
        messageStatuses[msgId] = GroupMessageStatus(
          messageId: msgId,
          readReceipts: currentStatus.readReceipts,
          deliveredTo: currentStatus.deliveredTo,
          status: success ? MessageDeliveryStatus.sent : MessageDeliveryStatus.failed,
        );
      } else {
        messageStatuses[msgId] = GroupMessageStatus(
          messageId: msgId,
          readReceipts: [],
          deliveredTo: [],
          status: success ? MessageDeliveryStatus.sent : MessageDeliveryStatus.failed,
        );
      }
    }
  }

  void _handleReadReceipts(List<ChatMessage> readMessages) {
    for (final msg in readMessages) {
      final msgId = msg.msgId;
      final readerId = msg.from ?? '';
      
      // Mock member data - replace with actual member lookup
      final memberName = _getMemberName(readerId);
      final memberAvatar = _getMemberAvatar(readerId);
      
      final receipt = ReadReceipt(
        userId: readerId,
        userName: memberName,
        userAvatar: memberAvatar,
        readAt: DateTime.now(),
      );
      
      final currentStatus = messageStatuses[msgId];
      if (currentStatus != null) {
        final updatedReceipts = List<ReadReceipt>.from(currentStatus.readReceipts);
        if (!updatedReceipts.any((r) => r.userId == readerId)) {
          updatedReceipts.add(receipt);
        }
        
        messageStatuses[msgId] = GroupMessageStatus(
          messageId: msgId,
          readReceipts: updatedReceipts,
          deliveredTo: currentStatus.deliveredTo,
          status: MessageDeliveryStatus.read,
        );
      }
    }
  }

  void _handleDeliveryReceipts(List<ChatMessage> deliveredMessages) {
    for (final msg in deliveredMessages) {
      final msgId = msg.msgId;
      final deliveredTo = msg.from ?? '';
      
      final currentStatus = messageStatuses[msgId];
      if (currentStatus != null) {
        final updatedDeliveredTo = List<String>.from(currentStatus.deliveredTo);
        if (!updatedDeliveredTo.contains(deliveredTo)) {
          updatedDeliveredTo.add(deliveredTo);
        }
        
        messageStatuses[msgId] = GroupMessageStatus(
          messageId: msgId,
          readReceipts: currentStatus.readReceipts,
          deliveredTo: updatedDeliveredTo,
          status: MessageDeliveryStatus.delivered,
        );
      }
    }
  }

  void _updateMemberOnlineStatus(String memberId, bool isOnline) {
    onlineMembers[memberId] = isOnline;
  }

  String _getMemberName(String memberId) {
    // Mock data - replace with actual member lookup
    final memberNames = {
      'user1': 'Alice Johnson',
      'user2': 'Bob Smith',
      'user3': 'Carol Davis',
      'admin': 'Group Admin',
    };
    return memberNames[memberId] ?? memberId;
  }

  String? _getMemberAvatar(String memberId) {
    // Mock data - replace with actual avatar lookup
    final memberAvatars = {
      'user1': 'https://i.pravatar.cc/150?img=1',
      'user2': 'https://i.pravatar.cc/150?img=2',
      'user3': 'https://i.pravatar.cc/150?img=3',
      'admin': 'https://i.pravatar.cc/150?img=4',
    };
    return memberAvatars[memberId];
  }

  bool isUserOnline(String userId) {
    return onlineMembers[userId] ?? false;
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
      final mentionInfo = _extractMentions(sanitized);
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
            targetId: groupId,
            filePath: file.path,
            displayName: file.path.split('/').last,
            chatType: ChatType.ChatRoom,
          );
          break;

        case app_msg.MessageType.FILE:
          if (file == null) throw Exception("File required");
          chatMsg = ChatMessage.createFileSendMessage(
            targetId: groupId,
            filePath: file.path,
            displayName: file.path.split('/').last,
            chatType: ChatType.ChatRoom,
          );
          break;

        case app_msg.MessageType.VOICE:
          if (file == null) throw Exception("Voice file required");
          chatMsg = ChatMessage.createVoiceSendMessage(
            targetId: groupId,
            filePath: file.path,
            duration: ext?['duration'] ?? 0,
            chatType: ChatType.ChatRoom,
          );
          break;

        case app_msg.MessageType.VIDEO:
          if (file == null) throw Exception("Video file required");
          chatMsg = ChatMessage.createVideoSendMessage(
            targetId: groupId,
            filePath: file.path,
            displayName: file.path.split('/').last,
            chatType: ChatType.ChatRoom,
          );
          break;

        default:
          throw UnsupportedError("Unsupported message type: $type");
      }

      final mergedAttributes = <String, dynamic>{};
      if (ext != null) {
        mergedAttributes.addAll(ext);
      }
      if (mentionInfo.userIds.isNotEmpty) {
        mergedAttributes['mentions'] = mentionInfo.userIds;
        mergedAttributes['mentionNames'] = mentionInfo.displayNames;
      }
      if (mergedAttributes.isNotEmpty) {
        chatMsg.attributes = mergedAttributes;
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
        senderId: AgoraChatService.client.currentUserId ?? "",
        receiverId: channelId,
        channelId: channelId,
        text: sanitized,
        type: type,
        status: app_msg.MessageStatus.PROGRESS,
        direction: app_msg.MessageDirection.SEND,
        image: type == app_msg.MessageType.IMAGE ? file : null,
        file: type != app_msg.MessageType.IMAGE && type != app_msg.MessageType.VOICE ? file : null,
        audioPath: type == app_msg.MessageType.VOICE ? file?.path : null,
        body: body,
        timestamp: DateTime.now(),
      );

      messages.insert(0, appMessage);
      
      // Cache message locally for persistence
      await messageService.cacheLocalMessage(appMessage);
      
      // Send to Agora
      await agoraChatService.sendMessage(chatMsg).catchError((e) {
        log("Agora SendMessage Error: ${e.code} - ${e.description}");
      });

      if (mentionInfo.members.isNotEmpty) {
        _notifyMentionedUsers(
          mentionInfo.members,
          sanitized,
          chatMsg.msgId,
        );
      }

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

  void updateMentionSuggestions(String text) {
    final rawCursor = chatController.selection.baseOffset;
    final cursor = rawCursor < 0
        ? text.length
        : rawCursor > text.length
            ? text.length
            : rawCursor;
    final effectiveText = text.substring(0, cursor);
    final atIndex = effectiveText.lastIndexOf('@');

    if (atIndex == -1) {
      _clearMentions();
      return;
    }

    if (atIndex >= effectiveText.length) {
      _clearMentions();
      return;
    }

    if (atIndex > 0 && !RegExp(r'\s').hasMatch(effectiveText[atIndex - 1])) {
      _clearMentions();
      return;
    }

    final query = effectiveText.substring(atIndex + 1);
    if (query.contains(RegExp(r'\s'))) {
      _clearMentions();
      return;
    }

    mentionQuery.value = query;
    final normalizedQuery = _normalizeMentionKey(query);
    final candidates = roomMembers.where((m) {
      final nameKey = _normalizeMentionKey(m.firstName);
      final isSelf =
          m.agoraUsername == (AgoraChatService.client.currentUserId ?? '');
      return !isSelf && nameKey.startsWith(normalizedQuery);
    }).toList();

    mentionSuggestions.assignAll(candidates);
    showMentions.value = candidates.isNotEmpty;
  }

  void insertMention(ChatRoomMember member) {
    final text = chatController.text;
    final cursor = chatController.selection.baseOffset;
    final safeCursor = cursor >= 0 ? cursor : text.length;
    final prefix = text.substring(0, safeCursor);
    final suffix = text.substring(safeCursor);
    final atIndex = prefix.lastIndexOf('@');
    if (atIndex == -1) return;

    final before = prefix.substring(0, atIndex);
    final mentionText = '@${_normalizeMentionToken(member.firstName)} ';
    final newText = before + mentionText + suffix.replaceFirst(RegExp(r'^\\s*'), '');

    chatController.text = newText;
    chatController.selection = TextSelection.fromPosition(
      TextPosition(offset: (before + mentionText).length),
    );
    _clearMentions();
  }

  void _clearMentions() {
    mentionQuery.value = '';
    mentionSuggestions.clear();
    showMentions.value = false;
  }

  String _normalizeMentionToken(String name) {
    return name.replaceAll(RegExp(r'\\s+'), '');
  }

  String _normalizeMentionKey(String input) {
    return input.replaceAll(RegExp(r'\\s+'), '').toLowerCase();
  }

  _MentionInfo _extractMentions(String text) {
    final regex = RegExp(r'@([A-Za-z0-9_]+)');
    final matches = regex.allMatches(text);
    final members = <ChatRoomMember>[];
    final userIds = <String>[];
    final displayNames = <String>[];

    for (final m in matches) {
      final raw = m.group(1) ?? '';
      final key = _normalizeMentionKey(raw);
      final member = roomMembers.firstWhereOrNull(
        (rm) => _normalizeMentionKey(rm.firstName) == key,
      );
      if (member != null &&
          member.agoraUsername != (AgoraChatService.client.currentUserId ?? '') &&
          !userIds.contains(member.agoraUsername)) {
        members.add(member);
        userIds.add(member.agoraUsername);
        displayNames.add(member.firstName);
      }
    }

    return _MentionInfo(
      members: members,
      userIds: userIds,
      displayNames: displayNames,
    );
  }

  Future<void> _notifyMentionedUsers(
    List<ChatRoomMember> members,
    String text,
    String messageId,
  ) async {
    for (final member in members) {
      try {
        final cmdMessage = ChatMessage.createCmdSendMessage(
          targetId: member.agoraUsername,
          action: 'group_mention',
          deliverOnlineOnly: true,
        );
        cmdMessage.attributes = {
          'roomId': groupId,
          'channelId': channelId,
          'messageId': messageId,
          'from': AgoraChatService.client.currentUserId ?? '',
          'text': text,
        };
        await AgoraChatService.client.chatManager.sendMessage(cmdMessage);
      } catch (e) {
        log('Failed to notify mention for ${member.agoraUsername}: $e');
      }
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
              leading: const Icon(Icons.attach_file),
              title: const Text('Document'),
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
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Video'),
              onTap: () async {
                Navigator.pop(context);
                final pickedFile = await _imagePicker.pickVideo(source: ImageSource.gallery);
                if (pickedFile != null) {
                  File videoFile = File(pickedFile.path);
                  await sendMessage(
                      content: '', type: app_msg.MessageType.VIDEO, file: videoFile);
                }
              },
            ),
          ],
        ),
      ),
    );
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
      final fileName = 'room_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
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
      log('Started recording room voice note to: $_audioPath');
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

  Future<void> leaveRoom() async {
    try {
      showLoading();
      await agoraChatService.leaveChatRoom(groupId);
      Get.back(); // Close loading dialog
      showSuccess('Left room successfully');
    } catch (e) {
      Get.back();
      showError('Failed to leave room: $e');
      log("⚠️ Error leaving chat room: $e");
    }
  }

  @override
  void onClose() {
    log("🔚 Closing GroupConversationController");
    _removeHandlers();
    _typingDebounceTimer?.cancel();
    _recordingTimer?.cancel();
    _audioRecorder.dispose();
    chatController.dispose();

    super.onClose();
  }
}

class _MentionInfo {
  final List<ChatRoomMember> members;
  final List<String> userIds;
  final List<String> displayNames;

  _MentionInfo({
    required this.members,
    required this.userIds,
    required this.displayNames,
  });
}
