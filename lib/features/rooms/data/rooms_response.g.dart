// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rooms_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatRoomsResponse _$ChatRoomsResponseFromJson(Map<String, dynamic> json) =>
    ChatRoomsResponse(
      error: json['error'] as bool,
      message: json['message'] as String,
      data: ChatRoomsData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ChatRoomsResponseToJson(ChatRoomsResponse instance) =>
    <String, dynamic>{
      'error': instance.error,
      'message': instance.message,
      'data': instance.data,
    };

ChatRoomsData _$ChatRoomsDataFromJson(Map<String, dynamic> json) =>
    ChatRoomsData(
      data: (json['data'] as List<dynamic>)
          .map((e) => ChatRoom.fromJson(e as Map<String, dynamic>))
          .toList(),
      metadata: Metadata.fromJson(json['metadata'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ChatRoomsDataToJson(ChatRoomsData instance) =>
    <String, dynamic>{
      'data': instance.data,
      'metadata': instance.metadata,
    };

ChatRoom _$ChatRoomFromJson(Map<String, dynamic> json) => ChatRoom(
      id: json['_id'] as String,
      roomName: json['roomName'] as String,
      groupId: json['groupId'] as String,
      avatar: json['avatar'] as String,
      description: json['description'] as String,
      roomType: json['roomType'] as String,
      memberCount: (json['memberCount'] as num).toInt(),
      isMember: json['isMember'] as bool,
      category: Category.fromJson(json['category'] as Map<String, dynamic>),
      groupCreator:
          GroupCreator.fromJson(json['groupCreator'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ChatRoomToJson(ChatRoom instance) => <String, dynamic>{
      '_id': instance.id,
      'roomName': instance.roomName,
      'groupId': instance.groupId,
      'avatar': instance.avatar,
      'description': instance.description,
      'roomType': instance.roomType,
      'memberCount': instance.memberCount,
      'isMember': instance.isMember,
      'category': instance.category,
      'groupCreator': instance.groupCreator,
    };

Category _$CategoryFromJson(Map<String, dynamic> json) => Category(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      isActive: json['isActive'] as bool,
      createdBy: json['createdBy'] as String,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
    );

Map<String, dynamic> _$CategoryToJson(Category instance) => <String, dynamic>{
      '_id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'isActive': instance.isActive,
      'createdBy': instance.createdBy,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

GroupCreator _$GroupCreatorFromJson(Map<String, dynamic> json) => GroupCreator(
      id: json['_id'] as String,
      firstName: json['firstName'] as String,
      bio: json['bio'] as String?,
      agoraUsername: json['agoraUsername'] as String,
      address: json['address'] as String,
      pictures: (json['pictures'] as List<dynamic>)
          .map((e) => Picture.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$GroupCreatorToJson(GroupCreator instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'firstName': instance.firstName,
      'bio': instance.bio,
      'agoraUsername': instance.agoraUsername,
      'address': instance.address,
      'pictures': instance.pictures,
    };

Picture _$PictureFromJson(Map<String, dynamic> json) => Picture(
      url: json['url'] as String,
      current: json['current'] as bool,
      order: (json['order'] as num).toInt(),
    );

Map<String, dynamic> _$PictureToJson(Picture instance) => <String, dynamic>{
      'url': instance.url,
      'current': instance.current,
      'order': instance.order,
    };

Metadata _$MetadataFromJson(Map<String, dynamic> json) => Metadata(
      total: (json['total'] as num).toInt(),
      perPage: (json['perPage'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      lastPage: (json['lastPage'] as num).toInt(),
    );

Map<String, dynamic> _$MetadataToJson(Metadata instance) => <String, dynamic>{
      'total': instance.total,
      'perPage': instance.perPage,
      'page': instance.page,
      'lastPage': instance.lastPage,
    };
