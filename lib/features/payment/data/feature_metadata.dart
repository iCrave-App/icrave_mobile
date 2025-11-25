import 'package:icrave_mobile/features/payment/data/feature_configuration.dart';
import 'package:json_annotation/json_annotation.dart';

part 'feature_metadata.g.dart';

@JsonSerializable(explicitToJson: true)
class FeatureMetadata {
  final String displayName;
  final List<String>? allowedValues;
  final FeatureConfiguration? configuration;

  FeatureMetadata({
    required this.displayName,
    this.allowedValues,
    this.configuration,
  });

  factory FeatureMetadata.fromJson(Map<String, dynamic> json) =>
      _$FeatureMetadataFromJson(json);

  Map<String, dynamic> toJson() => _$FeatureMetadataToJson(this);
}
