import 'package:json_annotation/json_annotation.dart';

part 'rooms_response.g.dart';

GroupCreator? _groupCreatorFromJson(Object? value) {
  if (value is! Map || value.isEmpty) {
    return null;
  }

  return GroupCreator.fromJson(Map<String, dynamic>.from(value));
}

@JsonSerializable()
class ChatRoomsResponse {
  final bool error;
  final String message;
  final ChatRoomsData data;

  ChatRoomsResponse({
    required this.error,
    required this.message,
    required this.data,
  });

  factory ChatRoomsResponse.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomsResponseToJson(this);
}

@JsonSerializable()
class ChatRoomsData {
  final List<ChatRoom> data;
  final Metadata metadata;

  ChatRoomsData({
    required this.data,
    required this.metadata,
  });

  factory ChatRoomsData.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomsDataFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomsDataToJson(this);
}

@JsonSerializable()
class ChatRoom {
  @JsonKey(name: '_id')
  final String id;
  final String roomName;
  final String groupId;
  final String avatar;
  final String description;
  final String roomType;
  final int memberCount;
  final bool isMember;
  final Category category;
  @JsonKey(fromJson: _groupCreatorFromJson)
  final GroupCreator? groupCreator;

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
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) =>
      _$ChatRoomFromJson(json);

  Map<String, dynamic> toJson() => _$ChatRoomToJson(this);
}

@JsonSerializable()
class Category {
  @JsonKey(name: '_id')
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

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryToJson(this);
}

@JsonSerializable()
class GroupCreator {
  @JsonKey(name: '_id')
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

  factory GroupCreator.fromJson(Map<String, dynamic> json) =>
      _$GroupCreatorFromJson(json);

  Map<String, dynamic> toJson() => _$GroupCreatorToJson(this);
}

@JsonSerializable()
class Picture {
  final String url;
  final bool current;
  final int order;

  Picture({
    required this.url,
    required this.current,
    required this.order,
  });

  factory Picture.fromJson(Map<String, dynamic> json) =>
      _$PictureFromJson(json);

  Map<String, dynamic> toJson() => _$PictureToJson(this);
}

@JsonSerializable()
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

  factory Metadata.fromJson(Map<String, dynamic> json) =>
      _$MetadataFromJson(json);

  Map<String, dynamic> toJson() => _$MetadataToJson(this);
}
