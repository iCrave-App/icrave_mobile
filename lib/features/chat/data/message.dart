import 'dart:convert';
import 'dart:io';

enum MessageType {
  TXT,
  IMAGE,
  FILE,
  VOICE,
  CMD,
  LOCATION,
  CUSTOM,
  COMBINE,
  VIDEO
}

enum MessageStatus { CREATE, PROGRESS, SUCCESS, FAIL }

enum ChatType { Chat, GroupChat, ChatRoom }

enum MessageDirection { SEND, RECEIVE }

extension MessageTypeExtension on MessageType {
  String toShortString() => toString().split('.').last;
}

extension MessageStatusExtension on MessageStatus {
  String toShortString() => toString().split('.').last;
}

class Message {
  final String id;
  final String senderId;
  final String receiverId;
  final String channelId;
  final MessageType type;
  final MessageDirection direction;
  final DateTime timestamp;

  // Common message fields
  final String? text;
  final File? image;
  final File? file;
  final String? audioPath;

  // Agora-specific fields
  ChatType chatType;
  MessageStatus status;
  bool hasRead;
  bool hasDeliverAck;
  bool needGroupAck;
  bool isChatThreadMessage;
  bool onlineState;
  bool deliverOnlineOnly;
  bool isContentReplaced;
  Map<String, dynamic> body;

  // Translation support
  final Map<String, String>? translations;
  List<String>? targetLanguages = [];

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.channelId,
    required this.type,
    required this.direction,
    this.text,
    this.image,
    this.file,
    this.audioPath,
    this.status = MessageStatus.CREATE,
    this.chatType = ChatType.Chat,
    this.hasRead = false,
    this.hasDeliverAck = false,
    this.needGroupAck = false,
    this.isChatThreadMessage = false,
    this.onlineState = true,
    this.deliverOnlineOnly = false,
    this.isContentReplaced = false,
    this.body = const {},
    this.translations,
    this.targetLanguages,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory Message.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> parsedBody = {};
    final rawBody = json['body'] ?? json['attributes'];
    if (rawBody is String && rawBody.isNotEmpty) {
      try {
        parsedBody = Map<String, dynamic>.from(jsonDecode(rawBody));
      } catch (_) {
        parsedBody = {};
      }
    } else if (rawBody is Map<String, dynamic>) {
      parsedBody = Map<String, dynamic>.from(rawBody);
    }

    String? _resolvePath(dynamic value) {
      if (value is String && value.isNotEmpty) {
        return value;
      }
      return null;
    }

    File? _buildFile(dynamic value) {
      final path = _resolvePath(value);
      if (path == null) return null;
      final file = File(path);
      return file.existsSync() ? file : null;
    }

    final imageFile = _buildFile(json['image'] ?? json['imagePath']);
    final attachmentFile = _buildFile(json['file'] ?? json['filePath']);
    final resolvedAudioPath = _resolvePath(json['audioPath']);

    DateTime _parseTimestamp(dynamic value) {
      if (value is String && value.isNotEmpty) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.now();
    }

    return Message(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      receiverId: json['receiverId'] as String,
      channelId: json['channelId'] as String,
      type: _messageTypeFromDynamic(json['type']),
      direction: (() {
        final dir = json['direction'];
        if (dir is String) {
          final lower = dir.toLowerCase();
          if (lower == 'send' || lower == 'sender' || lower == 'outgoing') {
            return MessageDirection.SEND;
          }
          if (lower == 'rec' || lower == 'receive' || lower == 'incoming') {
            return MessageDirection.RECEIVE;
          }
        }
        final isSent = json['isSent'];
        if (isSent is int) {
          return isSent == 1 ? MessageDirection.SEND : MessageDirection.RECEIVE;
        }
        return MessageDirection.RECEIVE;
      })(),
      text: json['text'] as String?,
      image: imageFile,
      file: attachmentFile,
      audioPath: resolvedAudioPath,
      status: _messageStatusFromInt(json['status'] as int?),
      chatType: _chatTypeFromDynamic(json['chatType']),
      hasRead: _boolFromDynamic(json['hasRead']),
      hasDeliverAck: _boolFromDynamic(json['hasDeliverAck']),
      needGroupAck: _boolFromDynamic(json['needGroupAck']),
      isChatThreadMessage: _boolFromDynamic(json['isThread']),
      onlineState: json['onlineState'] as bool? ?? true,
      deliverOnlineOnly: json['deliverOnlineOnly'] as bool? ?? false,
      isContentReplaced: json['isContentReplaced'] as bool? ?? false,
      body: parsedBody,
      translations: (json['translations'] as Map<String, dynamic>?)
          ?.cast<String, String>(),
      targetLanguages:
          (json['targetLanguages'] as List<dynamic>?)?.cast<String>(),
      timestamp: _parseTimestamp(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'channelId': channelId,
      'type': type.toShortString(),
      'direction': direction == MessageDirection.SEND ? 'send' : 'rec',
      'text': text,
      'image': image?.path,
      'file': file?.path,
      'audioPath': audioPath,
      'status': _messageStatusToInt(status),
      'chatType': _chatTypeToInt(chatType),
      'hasRead': hasRead,
      'hasDeliverAck': hasDeliverAck,
      'needGroupAck': needGroupAck,
      'isThread': isChatThreadMessage,
      'onlineState': onlineState,
      'deliverOnlineOnly': deliverOnlineOnly,
      'isContentReplaced': isContentReplaced,
      'attributes': body,
      'body': body,
      'translations': translations,
      'targetLanguages': targetLanguages,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  Map<String, dynamic> toDbJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'channelId': channelId,
      'text': text,
      'type': type.toShortString(),
      'status': _messageStatusToInt(status),
      'isSent': direction == MessageDirection.SEND ? 1 : 0,
      'timestamp': timestamp.toIso8601String(),
      'body': jsonEncode(body),
      'imagePath': image?.path,
      'filePath': file?.path,
      'audioPath': audioPath,
    };
  }

  /*
  Map<String, dynamic> toEmJson() {
    final bodyContent = _buildBodyContent();

    return {
      'from': senderId,
      'to': receiverId,
      'msgId': id,
      'chatType': _chatTypeToInt(chatType),
      'direction': direction == MessageDirection.SEND ? 'send' : 'rec',
      'status': _messageStatusToInt(status),
      'timestamp': timestamp.millisecondsSinceEpoch,
      'conversationId': channelId,
      'hasRead': hasRead,
      'hasDeliverAck': hasDeliverAck,
      'needGroupAck': needGroupAck,
      'isThread': isChatThreadMessage,
      'onlineState': onlineState,
      'deliverOnlineOnly': deliverOnlineOnly,
      'receiverList': receiverList,
      'body': bodyContent,
      'attributes': attributes,
      'isContentReplaced': isContentReplaced,
    };
  }

  Map<String, dynamic> _buildBodyContent() {
    switch (type) {
      case MessageType.TXT:
        return {
          'type': 'txt',
          'content': text ?? '',
          //'translations': translations,
        //  'targetLanguages': targetLanguages,
        };

      case MessageType.IMAGE:
        return {
          'type': 'img',
          'localPath': image?.path,
          'displayName': displayName ?? 'image_${timestamp.millisecondsSinceEpoch}',
          'fileSize': fileSize,
          'width': width?.toInt(),
          'height': height?.toInt(),
          'thumbnailLocalPath': thumbnailPath,
        };

      case MessageType.FILE:
        return {
          'type': 'file',
          'localPath': file?.path,
          'displayName': displayName ?? 'file_${timestamp.millisecondsSinceEpoch}',
          'fileSize': fileSize,
        };

      case MessageType.VOICE:
        return {
          'type': 'voice',
          'localPath': audioPath,
          'duration': duration ?? 0,
          'fileSize': fileSize,
        };

      case MessageType.VIDEO:
        return {
          'type': 'video',
          'localPath': file?.path,
          'duration': duration ?? 0,
          'fileSize': fileSize,
          'thumbnailLocalPath': thumbnailPath,
          'displayName': displayName ?? 'video_${timestamp.millisecondsSinceEpoch}',
        };



      case MessageType.LOCATION:
        return {
          'type': 'loc',
          'latitude': width,
          'longitude': height,
          'address': text,
        };

      case MessageType.CUSTOM:
        return {
          'type': 'custom',
          'event': text,
          'params': attributes,
        };

      default:
        return {'type': 'txt', 'content': 'Unsupported message type'};
    }
  }

 */

  // Conversion helpers
  static MessageType _messageTypeFromDynamic(dynamic value) {
    if (value is int) {
      if (value >= 0 && value < MessageType.values.length) {
        return MessageType.values[value];
      }
    }
    if (value is String) {
      return MessageType.values.firstWhere(
        (e) => e.toShortString().toLowerCase() == value.toLowerCase(),
        orElse: () => MessageType.TXT,
      );
    }
    return MessageType.TXT;
  }

  static int _chatTypeToInt(ChatType type) {
    return type == ChatType.GroupChat
        ? 1
        : type == ChatType.ChatRoom
            ? 2
            : 0;
  }

  static ChatType _chatTypeFromDynamic(dynamic type) {
    if (type is int) {
      return type == 2
          ? ChatType.ChatRoom
          : type == 1
              ? ChatType.GroupChat
              : ChatType.Chat;
    }
    if (type is String) {
      final lower = type.toLowerCase();
      if (lower.contains('group')) {
        return ChatType.GroupChat;
      }
      if (lower.contains('room')) {
        return ChatType.ChatRoom;
      }
    }
    return ChatType.Chat;
  }

  static int _messageStatusToInt(MessageStatus status) {
    switch (status) {
      case MessageStatus.CREATE:
        return 0;
      case MessageStatus.PROGRESS:
        return 1;
      case MessageStatus.SUCCESS:
        return 2;
      case MessageStatus.FAIL:
        return 3;
      default:
        return 1;
    }
  }

  static MessageStatus _messageStatusFromInt(int? status) {
    switch (status) {
      case 0:
        return MessageStatus.CREATE;
      case 1:
        return MessageStatus.PROGRESS;
      case 2:
        return MessageStatus.SUCCESS;
      case 3:
        return MessageStatus.FAIL;
      default:
        return MessageStatus.PROGRESS;
    }
  }

  static bool _boolFromDynamic(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      final lower = value.toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
    return false;
  }

  Message copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? channelId,
    MessageType? type,
    MessageDirection? direction,
    String? text,
    File? image,
    File? file,
    String? audioPath,
    MessageStatus? status,
    ChatType? chatType,
    bool? hasRead,
    bool? hasDeliverAck,
    bool? needGroupAck,
    bool? isChatThreadMessage,
    bool? onlineState,
    bool? deliverOnlineOnly,
    bool? isContentReplaced,
    Map<String, dynamic>? attributes,
    List<String>? receiverList,
    String? displayName,
    int? fileSize,
    double? width,
    double? height,
    String? thumbnailPath,
    int? duration,
    Map<String, String>? translations,
    List<String>? targetLanguages,
    DateTime? timestamp,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      channelId: channelId ?? this.channelId,
      type: type ?? this.type,
      direction: direction ?? this.direction,
      text: text ?? this.text,
      image: image ?? this.image,
      file: file ?? this.file,
      audioPath: audioPath ?? this.audioPath,
      status: status ?? this.status,
      chatType: chatType ?? this.chatType,
      hasRead: hasRead ?? this.hasRead,
      hasDeliverAck: hasDeliverAck ?? this.hasDeliverAck,
      needGroupAck: needGroupAck ?? this.needGroupAck,
      isChatThreadMessage: isChatThreadMessage ?? this.isChatThreadMessage,
      onlineState: onlineState ?? this.onlineState,
      deliverOnlineOnly: deliverOnlineOnly ?? this.deliverOnlineOnly,
      isContentReplaced: isContentReplaced ?? this.isContentReplaced,
      body: attributes ?? this.body,
      translations: translations ?? this.translations,
      targetLanguages: targetLanguages ?? this.targetLanguages,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
