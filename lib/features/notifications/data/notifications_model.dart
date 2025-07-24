import '../../../utils/constants/crave_enums.dart';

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
  final Map<String, dynamic>? metadata;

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
      metadata: json['metadata'] != null ? Map<String, dynamic>.from(json['metadata']) : null,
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
      if (metadata != null) 'metadata': metadata,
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
    Map<String, dynamic>? metadata,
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
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  String toString() {
    return 'NotificationModel(id: $id, title: $title, type: ${type.label}, read: $read)';
  }
}

class NotificationListModel {
  final List<NotificationModel> data;
  final int total;
  final int perPage;
  final int page;
  final int lastPage;

  NotificationListModel({
    required this.data,
    required this.total,
    required this.perPage,
    required this.page,
    required this.lastPage,
  });


factory NotificationListModel.fromJson(Map<String, dynamic> json) {
  // Since response.data is already json['data'], we access its inner structure directly
  final innerData = json['data'] as List;
  final metadata = json['metadata'] as Map<String, dynamic>;

  return NotificationListModel(
    data: innerData.map((e) => NotificationModel.fromJson(e)).toList(),
    total: metadata['total'] as int,
    perPage: metadata['perPage'] as int,
    page: metadata['page'] as int,
    lastPage: metadata['lastPage'] as int,
  );
}

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((e) => e.toJson()).toList(),
      'metadata': {
        'total': total,
        'perPage': perPage,
        'page': page,
        'lastPage': lastPage,
      },
    };
  }
}
