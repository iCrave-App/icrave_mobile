// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_room_members_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatRoomMembersResponse _$ChatRoomMembersResponseFromJson(
        Map<String, dynamic> json) =>
    ChatRoomMembersResponse(
      error: json['error'] as bool,
      message: json['message'] as String,
      data: ChatRoomMembersData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ChatRoomMembersResponseToJson(
        ChatRoomMembersResponse instance) =>
    <String, dynamic>{
      'error': instance.error,
      'message': instance.message,
      'data': instance.data.toJson(),
    };

ChatRoomMembersData _$ChatRoomMembersDataFromJson(Map<String, dynamic> json) =>
    ChatRoomMembersData(
      members: (json['data'] as List<dynamic>)
          .map((e) => ChatRoomMember.fromJson(e as Map<String, dynamic>))
          .toList(),
      metadata: ChatRoomMeta.fromJson(json['metadata'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ChatRoomMembersDataToJson(
        ChatRoomMembersData instance) =>
    <String, dynamic>{
      'data': instance.members.map((e) => e.toJson()).toList(),
      'metadata': instance.metadata.toJson(),
    };

ChatRoomMember _$ChatRoomMemberFromJson(Map<String, dynamic> json) =>
    ChatRoomMember(
      role: json['role'] as String,
      joinedAt: json['joinedAt'] as String,
      id: json['_id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String?,
      agoraUsername: json['agoraUsername'] as String,
      bio: json['bio'] as String?,
      pictures: (json['pictures'] as List<dynamic>)
          .map((e) => MemberPicture.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ChatRoomMemberToJson(ChatRoomMember instance) =>
    <String, dynamic>{
      'role': instance.role,
      'joinedAt': instance.joinedAt,
      '_id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'agoraUsername': instance.agoraUsername,
      'bio': instance.bio,
      'pictures': instance.pictures.map((e) => e.toJson()).toList(),
    };

MemberPicture _$MemberPictureFromJson(Map<String, dynamic> json) =>
    MemberPicture(
      url: json['url'] as String,
      order: (json['order'] as num).toInt(),
      current: json['current'] as bool,
    );

Map<String, dynamic> _$MemberPictureToJson(MemberPicture instance) =>
    <String, dynamic>{
      'url': instance.url,
      'order': instance.order,
      'current': instance.current,
    };

ChatRoomMeta _$ChatRoomMetaFromJson(Map<String, dynamic> json) => ChatRoomMeta(
      total: (json['total'] as num).toInt(),
      perPage: (json['perPage'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      lastPage: (json['lastPage'] as num).toInt(),
    );

Map<String, dynamic> _$ChatRoomMetaToJson(ChatRoomMeta instance) =>
    <String, dynamic>{
      'total': instance.total,
      'perPage': instance.perPage,
      'page': instance.page,
      'lastPage': instance.lastPage,
    };
