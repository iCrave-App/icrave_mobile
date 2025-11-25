// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionCategory _$SubscriptionCategoryFromJson(
        Map<String, dynamic> json) =>
    SubscriptionCategory(
      internalId: json['_id'] as String?,
      name: json['name'] as String?,
      description: json['description'] as String?,
      slug: json['slug'] as String?,
      icon: json['icon'] as String?,
      color: json['color'] as String?,
      isActive: json['isActive'] as bool?,
      displayOrder: (json['displayOrder'] as num?)?.toInt(),
      canBeUpgraded: json['canBeUpgraded'] as bool?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      plans: (json['plans'] as List<dynamic>?)
          ?.map((e) => SubscriptionPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
      features: (json['features'] as List<dynamic>?)
          ?.map((e) => Feature.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SubscriptionCategoryToJson(
        SubscriptionCategory instance) =>
    <String, dynamic>{
      '_id': instance.internalId,
      'name': instance.name,
      'description': instance.description,
      'slug': instance.slug,
      'icon': instance.icon,
      'color': instance.color,
      'isActive': instance.isActive,
      'displayOrder': instance.displayOrder,
      'canBeUpgraded': instance.canBeUpgraded,
      'metadata': instance.metadata,
      'plans': instance.plans?.map((e) => e.toJson()).toList(),
      'features': instance.features?.map((e) => e.toJson()).toList(),
    };
