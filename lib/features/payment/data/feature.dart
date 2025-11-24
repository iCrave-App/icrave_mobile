import 'package:icrave_mobile/features/payment/data/feature_metadata.dart';
import 'package:json_annotation/json_annotation.dart';

part 'feature.g.dart';
@JsonSerializable(explicitToJson: true)
class Feature {
  @JsonKey(name: '_id')
  final String? internalId;

  final String? key;
  final String? name;
  final String? description;

  final String? tier;
  final List<dynamic>? tags;                // ← FIX (API uses unquoted values)
  
  final Map<String, dynamic>? metadata;     // ← FIX
  final bool? isActive;

  final String? categoryFeatureId;
  final bool? categoryFeatureIsActive;
  final String? accessType;

  final int? priority;

  final Map<String, dynamic>? configuration;

  Feature({
    this.internalId,
    this.key,
    this.name,
    this.description,
    this.tier,
    this.tags,
    this.metadata,
    this.isActive,
    this.categoryFeatureId,
    this.categoryFeatureIsActive,
    this.accessType,
    this.priority,
    this.configuration,
  });

  factory Feature.fromJson(Map<String, dynamic> json) =>
      _$FeatureFromJson(json);

  Map<String, dynamic> toJson() => _$FeatureToJson(this);
}
