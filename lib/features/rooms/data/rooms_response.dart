class ChatRoomsResponse {
  final bool error;
  final String message;
  final ChatRoomsData data;

  ChatRoomsResponse({
    required this.error,
    required this.message,
    required this.data,
  });

  factory ChatRoomsResponse.fromJson(Map<String, dynamic> json) {
    return ChatRoomsResponse(
      error: json['error'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? ChatRoomsData.fromJson(json['data'])
          : ChatRoomsData(data: [], metadata: Metadata(total: 0, perPage: 10, page: 1, lastPage: 1)),
    );
  }

  Map<String, dynamic> toJson() => {
        'error': error,
        'message': message,
        'data': data.toJson(),
      };
}

class ChatRoomsData {
  final List<ChatRoom> data;
  final Metadata metadata;

  ChatRoomsData({
    required this.data,
    required this.metadata,
  });

  factory ChatRoomsData.fromJson(Map<String, dynamic> json) {
    var rawList = json['data'] ?? json['rooms'] ?? [];
    List<ChatRoom> roomsList = [];
    if (rawList is List) {
      roomsList = rawList
          .where((item) => item != null && item is Map<String, dynamic>)
          .map((item) => ChatRoom.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return ChatRoomsData(
      data: roomsList,
      metadata: json['metadata'] != null && json['metadata'] is Map<String, dynamic>
          ? Metadata.fromJson(json['metadata'])
          : Metadata(total: roomsList.length, perPage: 20, page: 1, lastPage: 1),
    );
  }

  Map<String, dynamic> toJson() => {
        'data': data.map((e) => e.toJson()).toList(),
        'metadata': metadata.toJson(),
      };
}

class ChatRoom {
  final String id;
  final String roomName;
  final String groupId;
  final String avatar;
  final String description;
  final String roomType;
  final int memberCount;
  final bool isMember;
  final Category category;
  final GroupCreator? groupCreator;
  final bool isLiveStageActive;
  final String liveStageTitle;
  final int liveStageListenersCount;

  ChatRoom({
    required this.id,
    required this.roomName,
    required this.groupId,
    required this.avatar,
    required this.description,
    required this.roomType,
    required this.memberCount,
    required this.isMember,
    required this.category,
    this.groupCreator,
    this.isLiveStageActive = false,
    this.liveStageTitle = '',
    this.liveStageListenersCount = 0,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    Category parsedCategory;
    if (json['category'] is Map<String, dynamic>) {
      parsedCategory = Category.fromJson(json['category']);
    } else {
      parsedCategory = Category(
        id: json['category']?.toString() ?? '',
        name: 'General',
        description: '',
        isActive: true,
        createdBy: '',
        createdAt: '',
        updatedAt: '',
      );
    }

    GroupCreator? parsedCreator;
    final rawCreator = json['groupCreator'] ?? json['createdBy'];
    if (rawCreator is Map<String, dynamic> && rawCreator.isNotEmpty) {
      parsedCreator = GroupCreator.fromJson(rawCreator);
    } else if (rawCreator is String && rawCreator.isNotEmpty) {
      parsedCreator = GroupCreator(
        id: rawCreator,
        firstName: 'Community Leader',
        bio: '',
        agoraUsername: 'admin',
        address: '',
        pictures: [],
      );
    }

    return ChatRoom(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      roomName: json['roomName']?.toString() ?? json['name']?.toString() ?? json['groupName']?.toString() ?? 'Chat Room',
      groupId: json['groupId']?.toString() ?? json['agoraRoomId']?.toString() ?? json['agoraChatGroupId']?.toString() ?? '',
      avatar: json['avatar']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      roomType: json['roomType']?.toString() ?? 'FREE',
      memberCount: (json['memberCount'] is num) ? (json['memberCount'] as num).toInt() : 0,
      isMember: json['isMember'] ?? false,
      category: parsedCategory,
      groupCreator: parsedCreator,
      isLiveStageActive: json['isLiveStageActive'] == true,
      liveStageTitle: json['liveStageTitle']?.toString() ?? '',
      liveStageListenersCount: (json['liveStageListenersCount'] is num)
          ? (json['liveStageListenersCount'] as num).toInt()
          : 0,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'roomName': roomName,
        'groupId': groupId,
        'avatar': avatar,
        'description': description,
        'roomType': roomType,
        'memberCount': memberCount,
        'isMember': isMember,
        'category': category.toJson(),
        'groupCreator': groupCreator?.toJson(),
        'isLiveStageActive': isLiveStageActive,
        'liveStageTitle': liveStageTitle,
        'liveStageListenersCount': liveStageListenersCount,
      };
}

class Category {
  final String id;
  final String name;
  final String description;
  final bool isActive;
  final String createdBy;
  final String createdAt;
  final String updatedAt;

  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Category',
      description: json['description']?.toString() ?? '',
      isActive: json['isActive'] ?? true,
      createdBy: json['createdBy']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'description': description,
        'isActive': isActive,
        'createdBy': createdBy,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}

class GroupCreator {
  final String id;
  final String firstName;
  final String? bio;
  final String agoraUsername;
  final String address;
  final List<Picture> pictures;

  GroupCreator({
    required this.id,
    required this.firstName,
    this.bio,
    required this.agoraUsername,
    required this.address,
    required this.pictures,
  });

  factory GroupCreator.fromJson(Map<String, dynamic> json) {
    var rawPics = json['pictures'] ?? [];
    List<Picture> picsList = [];
    if (rawPics is List) {
      picsList = rawPics
          .where((p) => p != null && p is Map<String, dynamic>)
          .map((p) => Picture.fromJson(p as Map<String, dynamic>))
          .toList();
    }

    return GroupCreator(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? 'User',
      bio: json['bio']?.toString(),
      agoraUsername: json['agoraUsername']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      pictures: picsList,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'firstName': firstName,
        'bio': bio,
        'agoraUsername': agoraUsername,
        'address': address,
        'pictures': pictures.map((e) => e.toJson()).toList(),
      };
}

class Picture {
  final String url;
  final bool current;
  final int order;

  Picture({
    required this.url,
    required this.current,
    required this.order,
  });

  factory Picture.fromJson(Map<String, dynamic> json) {
    return Picture(
      url: json['url']?.toString() ?? '',
      current: json['current'] ?? false,
      order: (json['order'] is num) ? (json['order'] as num).toInt() : 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'url': url,
        'current': current,
        'order': order,
      };
}

class Metadata {
  final int total;
  final int perPage;
  final int page;
  final int lastPage;

  Metadata({
    required this.total,
    required this.perPage,
    required this.page,
    required this.lastPage,
  });

  factory Metadata.fromJson(Map<String, dynamic> json) {
    return Metadata(
      total: (json['total'] is num) ? (json['total'] as num).toInt() : 0,
      perPage: (json['perPage'] is num) ? (json['perPage'] as num).toInt() : 10,
      page: (json['page'] is num) ? (json['page'] as num).toInt() : 1,
      lastPage: (json['lastPage'] is num) ? (json['lastPage'] as num).toInt() : 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'total': total,
        'perPage': perPage,
        'page': page,
        'lastPage': lastPage,
      };
}
