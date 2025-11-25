// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionPlan _$SubscriptionPlanFromJson(Map<String, dynamic> json) =>
    SubscriptionPlan(
      internalId: json['_id'] as String?,
      name: json['name'] as String?,
      description: json['description'] as String?,
      categoryId: json['categoryId'] as String?,
      revenueCatProductId: json['revenueCatProductId'] as String?,
      revenueCatEntitlement: json['revenueCatEntitlement'] as String?,
      revenueProductIdentifier: json['revenueProductIdentifier'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      billingPeriod: json['billingPeriod'] as String?,
      isActive: json['isActive'] as bool?,
      displayOrder: (json['displayOrder'] as num?)?.toInt(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SubscriptionPlanToJson(SubscriptionPlan instance) =>
    <String, dynamic>{
      '_id': instance.internalId,
      'name': instance.name,
      'description': instance.description,
      'categoryId': instance.categoryId,
      'revenueCatProductId': instance.revenueCatProductId,
      'revenueCatEntitlement': instance.revenueCatEntitlement,
      'revenueProductIdentifier': instance.revenueProductIdentifier,
      'price': instance.price,
      'billingPeriod': instance.billingPeriod,
      'isActive': instance.isActive,
      'displayOrder': instance.displayOrder,
      'metadata': instance.metadata,
    };
