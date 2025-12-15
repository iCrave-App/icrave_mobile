import 'package:json_annotation/json_annotation.dart';

part 'chat_room_members_response.g.dart';

@JsonSerializable(explicitToJson: true)
class ChatRoomMembersResponse {
  final bool error;
  final String message;
  final ChatRoomMembersData data;

  ChatRoomMembersResponse({
    required this.error,
    required this.message,
    required this.data,
  });

  factory ChatRoomMembersResponse.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomMembersResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomMembersResponseToJson(this);
}


@JsonSerializable(explicitToJson: true)
class ChatRoomMembersData {
  @JsonKey(name: 'data')
  final List<ChatRoomMember> members;

  final ChatRoomMeta metadata;

  ChatRoomMembersData({
    required this.members,
    required this.metadata,
  });

  factory ChatRoomMembersData.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomMembersDataFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomMembersDataToJson(this);
}


@JsonSerializable(explicitToJson: true)
class ChatRoomMember {
  final String role;
  final String joinedAt;

  @JsonKey(name: '_id')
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

  factory ChatRoomMember.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomMemberFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomMemberToJson(this);
}

@JsonSerializable()
class MemberPicture {
  final String url;
  final int order;
  final bool current;

  MemberPicture({
    required this.url,
    required this.order,
    required this.current,
  });

  factory MemberPicture.fromJson(Map<String, dynamic> json) =>
      _$MemberPictureFromJson(json);

  Map<String, dynamic> toJson() => _$MemberPictureToJson(this);
}

@JsonSerializable()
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

  factory ChatRoomMeta.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomMetaFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomMetaToJson(this);
}
