import 'package:icrave_mobile/features/payment/data/subscription_category.dart';
import 'package:json_annotation/json_annotation.dart';

part 'subscription_response.g.dart';

@JsonSerializable(explicitToJson: true)
class SubscriptionResponse {
  final bool? success;

  @JsonKey(name: 'data')
  final List<SubscriptionCategory>? categories;

  SubscriptionResponse({
    this.success,
    this.categories,
  });

  factory SubscriptionResponse.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionResponseToJson(this);
}

