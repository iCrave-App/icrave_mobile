// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_metadata.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryMetadata _$CategoryMetadataFromJson(Map<String, dynamic> json) =>
    CategoryMetadata(
      level: (json['level'] as num).toInt(),
      badgeName: json['badgeName'] as String,
    );

Map<String, dynamic> _$CategoryMetadataToJson(CategoryMetadata instance) =>
    <String, dynamic>{
      'level': instance.level,
      'badgeName': instance.badgeName,
    };
