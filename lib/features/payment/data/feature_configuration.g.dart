// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_configuration.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeatureConfiguration _$FeatureConfigurationFromJson(
        Map<String, dynamic> json) =>
    FeatureConfiguration(
      limit: (json['limit'] as num?)?.toInt(),
      resetPeriod: json['resetPeriod'] as String?,
    );

Map<String, dynamic> _$FeatureConfigurationToJson(
        FeatureConfiguration instance) =>
    <String, dynamic>{
      'limit': instance.limit,
      'resetPeriod': instance.resetPeriod,
    };
