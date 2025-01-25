class Interest {
  String? id;
  String? name;
  bool? isActive;
  int? userCount;
  DateTime? createdAt;
  DateTime? updatedAt;

  Interest({
    this.id,
    this.name,
    this.isActive,
    this.userCount,
    this.createdAt,
    this.updatedAt,
  });

  // Factory constructor to create an instance from a JSON map
  factory Interest.fromJson(Map<String, dynamic> json) {
    return Interest(
      id: json['_id'],
      name: json['name'],
      isActive: json['isActive'],
      userCount: json['userCount'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  // Method to convert an instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'isActive': isActive,
      'userCount': userCount,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
