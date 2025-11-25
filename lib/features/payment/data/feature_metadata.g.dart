// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_metadata.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeatureMetadata _$FeatureMetadataFromJson(Map<String, dynamic> json) =>
    FeatureMetadata(
      displayName: json['displayName'] as String,
      allowedValues: (json['allowedValues'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      configuration: json['configuration'] == null
          ? null
          : FeatureConfiguration.fromJson(
              json['configuration'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FeatureMetadataToJson(FeatureMetadata instance) =>
    <String, dynamic>{
      'displayName': instance.displayName,
      'allowedValues': instance.allowedValues,
      'configuration': instance.configuration?.toJson(),
    };
