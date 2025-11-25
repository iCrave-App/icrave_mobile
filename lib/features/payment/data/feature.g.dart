// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Feature _$FeatureFromJson(Map<String, dynamic> json) => Feature(
      internalId: json['_id'] as String?,
      key: json['key'] as String?,
      name: json['name'] as String?,
      description: json['description'] as String?,
      tier: json['tier'] as String?,
      tags: json['tags'] as List<dynamic>?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      isActive: json['isActive'] as bool?,
      categoryFeatureId: json['categoryFeatureId'] as String?,
      categoryFeatureIsActive: json['categoryFeatureIsActive'] as bool?,
      accessType: json['accessType'] as String?,
      priority: (json['priority'] as num?)?.toInt(),
      configuration: json['configuration'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$FeatureToJson(Feature instance) => <String, dynamic>{
      '_id': instance.internalId,
      'key': instance.key,
      'name': instance.name,
      'description': instance.description,
      'tier': instance.tier,
      'tags': instance.tags,
      'metadata': instance.metadata,
      'isActive': instance.isActive,
      'categoryFeatureId': instance.categoryFeatureId,
      'categoryFeatureIsActive': instance.categoryFeatureIsActive,
      'accessType': instance.accessType,
      'priority': instance.priority,
      'configuration': instance.configuration,
    };
