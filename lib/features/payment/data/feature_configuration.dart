import 'package:json_annotation/json_annotation.dart';

part 'feature_configuration.g.dart';

@JsonSerializable()
class FeatureConfiguration {
  final int? limit;
  final String? resetPeriod;

  FeatureConfiguration({
    this.limit,
    this.resetPeriod,
  });

  factory FeatureConfiguration.fromJson(Map<String, dynamic> json) =>
      _$FeatureConfigurationFromJson(json);

  Map<String, dynamic> toJson() => _$FeatureConfigurationToJson(this);
}
