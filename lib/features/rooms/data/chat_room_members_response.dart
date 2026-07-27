class ChatRoomMembersResponse {
  final bool error;
  final String message;
  final ChatRoomMembersData data;

  ChatRoomMembersResponse({
    required this.error,
    required this.message,
    required this.data,
  });

  factory ChatRoomMembersResponse.fromJson(Map<String, dynamic> json) {
    return ChatRoomMembersResponse(
      error: json['error'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && json['data'] is Map<String, dynamic>
          ? ChatRoomMembersData.fromJson(json['data'])
          : ChatRoomMembersData(
              members: [],
              metadata: ChatRoomMeta(total: 0, perPage: 10, page: 1, lastPage: 1),
            ),
    );
  }

  Map<String, dynamic> toJson() => {
        'error': error,
        'message': message,
        'data': data.toJson(),
      };
}

class ChatRoomMembersData {
  final List<ChatRoomMember> members;
  final ChatRoomMeta metadata;

  ChatRoomMembersData({
    required this.members,
    required this.metadata,
  });

  factory ChatRoomMembersData.fromJson(Map<String, dynamic> json) {
    var rawMembers = json['data'] ?? json['members'] ?? [];
    List<ChatRoomMember> membersList = [];
    if (rawMembers is List) {
      membersList = rawMembers
          .where((m) => m != null && m is Map<String, dynamic>)
          .map((m) => ChatRoomMember.fromJson(m as Map<String, dynamic>))
          .toList();
    }

    return ChatRoomMembersData(
      members: membersList,
      metadata: json['metadata'] != null && json['metadata'] is Map<String, dynamic>
          ? ChatRoomMeta.fromJson(json['metadata'])
          : ChatRoomMeta(total: membersList.length, perPage: 10, page: 1, lastPage: 1),
    );
  }

  Map<String, dynamic> toJson() => {
        'data': members.map((e) => e.toJson()).toList(),
        'metadata': metadata.toJson(),
      };
}

class ChatRoomMember {
  final String role;
  final String joinedAt;
  final String id;
  final String firstName;
  final String? lastName;
  final String agoraUsername;
  final String? bio;
  final List<MemberPicture> pictures;

  ChatRoomMember({
    required this.role,
    required this.joinedAt,
    required this.id,
    required this.firstName,
    this.lastName,
    required this.agoraUsername,
    this.bio,
    required this.pictures,
  });

  factory ChatRoomMember.fromJson(Map<String, dynamic> json) {
    var rawPics = json['pictures'] ?? [];
    List<MemberPicture> picsList = [];
    if (rawPics is List) {
      picsList = rawPics
          .where((p) => p != null && p is Map<String, dynamic>)
          .map((p) => MemberPicture.fromJson(p as Map<String, dynamic>))
          .toList();
    }

    return ChatRoomMember(
      role: json['role']?.toString() ?? 'MEMBER',
      joinedAt: json['joinedAt']?.toString() ?? '',
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? json['agoraUsername']?.toString() ?? 'Member',
      lastName: json['lastName']?.toString(),
      agoraUsername: json['agoraUsername']?.toString() ?? '',
      bio: json['bio']?.toString(),
      pictures: picsList,
    );
  }

  Map<String, dynamic> toJson() => {
        'role': role,
        'joinedAt': joinedAt,
        '_id': id,
        'firstName': firstName,
        'lastName': lastName,
        'agoraUsername': agoraUsername,
        'bio': bio,
        'pictures': pictures.map((e) => e.toJson()).toList(),
      };
}

class MemberPicture {
  final String url;
  final int order;
  final bool current;

  MemberPicture({
    required this.url,
    required this.order,
    required this.current,
  });

  factory MemberPicture.fromJson(Map<String, dynamic> json) {
    return MemberPicture(
      url: json['url']?.toString() ?? '',
      order: (json['order'] is num) ? (json['order'] as num).toInt() : 0,
      current: json['current'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'url': url,
        'order': order,
        'current': current,
      };
}

class ChatRoomMeta {
  final int total;
  final int perPage;
  final int page;
  final int lastPage;

  ChatRoomMeta({
    required this.total,
    required this.perPage,
    required this.page,
    required this.lastPage,
  });

  factory ChatRoomMeta.fromJson(Map<String, dynamic> json) {
    return ChatRoomMeta(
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
