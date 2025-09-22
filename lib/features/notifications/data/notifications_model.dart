// ignore_for_file: public_member_api_docs, sort_constructors_first
import '../../../utils/constants/crave_enums.dart';

class NotiMetaData {
  String? blindDateId;
  String? proposedDate;
  String? venue;
  String? requestId;
  String? fromUserId;
  NotiMetaData({
    this.blindDateId,
    this.proposedDate,
    this.venue,
    this.requestId,
    this.fromUserId,
  });

  factory NotiMetaData.fromJson(Map<String, dynamic> json) {
    return NotiMetaData(
      blindDateId: json['blindDateId'] as String?,
      proposedDate: json['proposedDate'] as String?,
      venue: json['venue'] as String?,
      requestId: json['requestId'] as String?,
      fromUserId: json['fromUserId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (blindDateId != null) 'blindDateId': blindDateId,
      if (proposedDate != null) 'proposedDate': proposedDate,
      if (venue != null) 'venue': venue,
      if (requestId != null) 'requestId': requestId,
      if (fromUserId != null) 'fromUserId': fromUserId,
    };
  }
}

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String content;
  final bool read;
  final String entityId;
  final NotificationType type;
  final String createdAt;
  final String updatedAt;
  // final Map<String, dynamic>? metadata;
  final NotiMetaData? metadata;
  

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.read,
    required this.entityId,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
    this.metadata,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'] as String,
      userId: json['userId'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      read: json['read'] as bool,
      entityId: json['entityId'] as String,
      type: NotificationTypeExtension.fromString(json['type'] ?? ''),
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
      // metadata: json['metadata'] != null
      //     ? Map<String, dynamic>.from(json['metadata'])
      //     : null,
      metadata: json['metadata'] != null
          ? NotiMetaData.fromJson(json['metadata'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'title': title,
      'content': content,
      'read': read,
      'entityId': entityId,
      'type': type.label,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      // if (metadata != null) 'metadata': metadata,
      if (metadata != null) 'metadata': metadata!.toJson(),
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? content,
    bool? read,
    String? entityId,
    NotificationType? type,
    String? createdAt,
    String? updatedAt,
    NotiMetaData? metadata,
    // Map<String, dynamic>? metadata,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      content: content ?? this.content,
      read: read ?? this.read,
      entityId: entityId ?? this.entityId,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      // metadata: metadata ?? this.metadata,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  String toString() {
    return 'NotificationModel(id: $id, title: $title, type: ${type.label}, read: $read)';
  }
}

class NotificationListModel {
  final List<NotificationModel> notifications;
  final int total;
  final int perPage;
  final int page;
  final int lastPage;

  NotificationListModel({
    required this.notifications,
    required this.total,
    required this.perPage,
    required this.page,
    required this.lastPage,
  });

  factory NotificationListModel.fromJson(Map<String, dynamic> json) {
    // Since response.data is already json['data'], we access its inner structure directly
    final dataObject = json['data'] as Map<String, dynamic>;
    final notificationsList = dataObject['data'] as List;
    final metadata = dataObject['metadata'] as Map<String, dynamic>;

    return NotificationListModel(
      notifications: notificationsList
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: metadata['total'] as int,
      perPage: metadata['perPage'] as int,
      page: metadata['page'] as int,
      lastPage: metadata['lastPage'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': {
        'data': notifications.map((e) => e.toJson()).toList(),
        'metadata': {
          'total': total,
          'perPage': perPage,
          'page': page,
          'lastPage': lastPage,
        },
      },
    };
  }

  bool get hasMorePages => page < lastPage;

  int? get nextPage => hasMorePages ? page + 1 : null;

  int get unreadCount => notifications.where((n) => !n.read).length;
}
