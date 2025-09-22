// ignore_for_file: public_member_api_docs, sort_constructors_first
class PhysicalAppearance {
  final String? id;
  final String? name;
  final String? gender;
  final String? category;
  final bool? isActive;
  final num? userCount;
  final String? updatedAt;
  final String? createdAt;

  PhysicalAppearance(
      {this.id,
      this.name,
      this.gender,
      this.category,
      this.isActive,
      this.userCount,
      this.updatedAt,
      this.createdAt});

  factory PhysicalAppearance.fromJson(Map<String, dynamic> json) {
    return PhysicalAppearance(
      id: json['_id'] != null ? json['_id'] as String : "",
      name: json['name'] != null ? json['name'] as String : "",
      gender: json['gender'] != null ? json['gender'] as String : "",
      category: json['category'] != null ? json['category'] as String : "",
      isActive: json['isActive'] != null ? json['isActive'] as bool : false,
      userCount: json['userCount'] != null ? json['userCount'] as num : 0,
      updatedAt: json['updatedAt'] != null ? json['updatedAt'] as String : "",
      createdAt: json['createdAt'] != null ? json['createdAt'] as String : "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'gender': gender,
      'category': category,
      'isActive': isActive,
      'userCount': userCount,
      'updatedAt': updatedAt,
      'createdAt': createdAt,
    };
  }


    

  @override
  String toString() {
    return 'PhysicalAppearance(id: $id, name: $name, gender: $gender, category: $category, isActive: $isActive, userCount: $userCount, updatedAt: $updatedAt, createdAt: $createdAt)';
  }
}


class PhysicalAppearanceList{ 
  List<PhysicalAppearance> physicalAppearances;

  PhysicalAppearanceList({required this.physicalAppearances});

  factory PhysicalAppearanceList.fromJson(List<dynamic> jsonList) {
    return PhysicalAppearanceList(
      physicalAppearances: jsonList
          .map((json) => PhysicalAppearance.fromJson(json))
          .toList(),
    );
  }

  List<Map<String, dynamic>> toJson() {
    return physicalAppearances
        .map((appearance) => appearance.toJson())
        .toList();
  }
  @override
  String toString() {
    return 'PhysicalAppearanceList(physicalAppearances: $physicalAppearances)';
  }
}