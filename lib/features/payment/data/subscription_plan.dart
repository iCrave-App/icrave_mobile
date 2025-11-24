import 'package:json_annotation/json_annotation.dart';

part 'subscription_plan.g.dart';

@JsonSerializable()
class SubscriptionPlan {
  @JsonKey(name: '_id')
  final String? internalId;

  final String? name;
  final String? description;
  final String? categoryId;

  final String? revenueCatProductId;
  final String? revenueCatEntitlement;
  final String? revenueProductIdentifier;

  final double? price;
  final String? billingPeriod;

  final bool? isActive;
  final int? displayOrder;
  final Map<String, dynamic>? metadata;

  SubscriptionPlan({
    this.internalId,
    this.name,
    this.description,
    this.categoryId,
    this.revenueCatProductId,
    this.revenueCatEntitlement,
    this.revenueProductIdentifier,
    this.price,
    this.billingPeriod,
    this.isActive,
    this.displayOrder,
    this.metadata,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionPlanFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionPlanToJson(this);
}
