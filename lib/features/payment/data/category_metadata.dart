import 'package:json_annotation/json_annotation.dart';

part 'category_metadata.g.dart';

@JsonSerializable()
class CategoryMetadata {
  final int level;
  final String badgeName;

  CategoryMetadata({
    required this.level,
    required this.badgeName,
  });

  factory CategoryMetadata.fromJson(Map<String, dynamic> json) =>
      _$CategoryMetadataFromJson(json);

  Map<String, dynamic> toJson() => _$CategoryMetadataToJson(this);
}
