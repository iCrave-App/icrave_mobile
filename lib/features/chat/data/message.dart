import 'dart:io';

enum MessageType { TXT, IMAGE, FILE, VOICE, CMD, LOCATION, CUSTOM, COMBINE }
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
  Map<String, dynamic> attributes;
  List<String>? receiverList;

  // Media metadata
  final String? displayName;
  final int? fileSize;
  final double? width;
  final double? height;
  final String? thumbnailPath;
  final int? duration;

  // Translation support
  final Map<String, String>? translations;
   List<String>? targetLanguages=[];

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
    this.attributes = const {},
    this.receiverList,
    this.displayName,
    this.fileSize,
    this.width,
    this.height,
    this.thumbnailPath,
    this.duration,
    this.translations,
    this.targetLanguages,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      receiverId: json['receiverId'] as String,
      channelId: json['channelId'] as String,
      type: _messageTypeFromString(json['type'] as String),
      direction: json['direction'] == 'send'
          ? MessageDirection.SEND
          : MessageDirection.RECEIVE,
      text: json['text'] as String?,
      image: json['image'] != null ? File(json['image'] as String) : null,
      file: json['file'] != null ? File(json['file'] as String) : null,
      audioPath: json['audioPath'] as String?,
      status: _messageStatusFromInt(json['status'] as int?),
      chatType: _chatTypeFromInt(json['chatType'] as int?),
      hasRead: json['hasRead'] as bool? ?? false,
      hasDeliverAck: json['hasDeliverAck'] as bool? ?? false,
      needGroupAck: json['needGroupAck'] as bool? ?? false,
      isChatThreadMessage: json['isThread'] as bool? ?? false,
      onlineState: json['onlineState'] as bool? ?? true,
      deliverOnlineOnly: json['deliverOnlineOnly'] as bool? ?? false,
      isContentReplaced: json['isContentReplaced'] as bool? ?? false,
      attributes: Map<String, dynamic>.from(json['attributes'] ?? {}),
      receiverList: (json['receiverList'] as List<dynamic>?)?.cast<String>(),
      displayName: json['displayName'] as String?,
      fileSize: json['fileSize'] as int?,
      width: (json['width'] as num?)?.toDouble(),
      height: (json['height'] as num?)?.toDouble(),
      thumbnailPath: json['thumbnailPath'] as String?,
      duration: json['duration'] as int?,
      translations: (json['translations'] as Map<String, dynamic>?)?.cast<String, String>(),
      targetLanguages: (json['targetLanguages'] as List<dynamic>?)?.cast<String>(),
      timestamp: DateTime.parse(json['timestamp'] as String),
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
      'attributes': attributes,
      'receiverList': receiverList,
      'displayName': displayName,
      'fileSize': fileSize,
      'width': width,
      'height': height,
      'thumbnailPath': thumbnailPath,
      'duration': duration,
      'translations': translations,
      'targetLanguages': targetLanguages,
      'timestamp': timestamp.toIso8601String(),
    };
  }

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

  // Conversion helpers
  static MessageType _messageTypeFromString(String value) {
    return MessageType.values.firstWhere(
          (e) => e.toShortString().toLowerCase() == value.toLowerCase(),
      orElse: () => MessageType.TXT,
    );
  }

  static int _chatTypeToInt(ChatType type) {
    return type == ChatType.GroupChat ? 1 :
    type == ChatType.ChatRoom ? 2 : 0;
  }

  static ChatType _chatTypeFromInt(int? type) {
    return type == 2 ? ChatType.ChatRoom :
    type == 1 ? ChatType.GroupChat : ChatType.Chat;
  }

  static int _messageStatusToInt(MessageStatus status) {
    switch (status) {
      case MessageStatus.CREATE: return 0;
      case MessageStatus.PROGRESS: return 1;
      case MessageStatus.SUCCESS: return 2;
      case MessageStatus.FAIL: return 3;
      default: return 1;
    }
  }

  static MessageStatus _messageStatusFromInt(int? status) {
    switch (status) {
      case 0: return MessageStatus.CREATE;
      case 1: return MessageStatus.PROGRESS;
      case 2: return MessageStatus.SUCCESS;
      case 3: return MessageStatus.FAIL;
      default: return MessageStatus.PROGRESS;
    }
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
      attributes: attributes ?? this.attributes,
      receiverList: receiverList ?? this.receiverList,
      displayName: displayName ?? this.displayName,
      fileSize: fileSize ?? this.fileSize,
      width: width ?? this.width,
      height: height ?? this.height,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      duration: duration ?? this.duration,
      translations: translations ?? this.translations,
      targetLanguages: targetLanguages ?? this.targetLanguages,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}