import 'package:icrave_mobile/features/payment/data/category_metadata.dart';
import 'package:icrave_mobile/features/payment/data/feature.dart';
import 'package:icrave_mobile/features/payment/data/subscription_plan.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/black_bg_subscription_widgets.dart';
import 'package:json_annotation/json_annotation.dart';

part 'subscription_category.g.dart';

@JsonSerializable(explicitToJson: true)
class SubscriptionCategory {
  @JsonKey(name: '_id')
  final String? internalId;

  final String? name;
  final String? description;
  final String? slug;
  final String? icon;
  final String? color;

  final bool? isActive;
  final int? displayOrder;
  final bool? canBeUpgraded;

  final Map<String, dynamic>? metadata;     // ← FIX
  final List<SubscriptionPlan>? plans;
  final List<Feature>? features;

  SubscriptionCategory({
    this.internalId,
    this.name,
    this.description,
    this.slug,
    this.icon,
    this.color,
    this.isActive,
    this.displayOrder,
    this.canBeUpgraded,
    this.metadata,
    this.plans,
    this.features,
  });

  factory SubscriptionCategory.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionCategoryFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionCategoryToJson(this);
}

extension SubscriptionCategoryFeatures on SubscriptionCategory {
  List<Map<String, dynamic>> extractFeatures() {
    final safeFeatures = features ?? [];

    return safeFeatures.map((f) {
      final bool available =
          (f.accessType?.toLowerCase() == "unlimited") ||
          (f.accessType?.toLowerCase() == "enabled");

      return {
        "title": f.name,
        "available": available,
      };
    }).toList();
  }
}

extension SubscriptionCategoryPlans on SubscriptionCategory {
  List<PricingPlan> extractPricingPlans() {
    final safePlans = plans ?? []; // if null, return empty list

    return safePlans.map((p) {
      final billingRaw = p.billingPeriod?.toString().toLowerCase() ?? '';
      final billing = billingRaw.contains('week')
          ? 'weekly'
          : billingRaw.contains('month')
              ? 'monthly'
              : billingRaw.contains('year')
                  ? 'yearly'
                  : billingRaw;
      final priceFormatted = "\$${p.price}";

      // Detect best value (your rule can change)
      final bool isBestValue = billing == "yearly";

      return PricingPlan(
        title: p.name ?? "",
        subtitle: isBestValue ? "BEST VALUE" : p.description ?? " ",
        price: priceFormatted,
        tag: isBestValue ? "BEST VALUE" : "",
        period: billing,
        rcProductId:
            (p.revenueCatProductId?.isNotEmpty == true)
                ? p.revenueCatProductId
                : p.revenueProductIdentifier,
      );
    }).toList();
  }
}
