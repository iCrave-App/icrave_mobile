class FlashCravingModel {
  final String id;
  final String cravingText;
  final String category;
  final String locationName;
  final DateTime expiresAt;
  final int remainingSeconds;
  final String remainingTimeFormatted;
  final double? distanceKm;
  final String distanceFormatted;
  final int responseCount;
  final bool isMyCraving;
  final bool hasResponded;
  final DateTime createdAt;
  final FlashCravingUser user;

  FlashCravingModel({
    required this.id,
    required this.cravingText,
    required this.category,
    required this.locationName,
    required this.expiresAt,
    required this.remainingSeconds,
    required this.remainingTimeFormatted,
    this.distanceKm,
    required this.distanceFormatted,
    required this.responseCount,
    required this.isMyCraving,
    required this.hasResponded,
    required this.createdAt,
    required this.user,
  });

  factory FlashCravingModel.fromJson(Map<String, dynamic> json) {
    return FlashCravingModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      cravingText: json['cravingText'] ?? '',
      category: json['category'] ?? 'food',
      locationName: json['locationName'] ?? 'Nearby',
      expiresAt: json['expiresAt'] != null ? DateTime.tryParse(json['expiresAt'].toString()) ?? DateTime.now() : DateTime.now(),
      remainingSeconds: json['remainingSeconds'] ?? 0,
      remainingTimeFormatted: json['remainingTimeFormatted'] ?? '',
      distanceKm: json['distanceKm'] != null ? double.tryParse(json['distanceKm'].toString()) : null,
      distanceFormatted: json['distanceFormatted'] ?? 'Nearby',
      responseCount: json['responseCount'] ?? 0,
      isMyCraving: json['isMyCraving'] ?? false,
      hasResponded: json['hasResponded'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now() : DateTime.now(),
      user: FlashCravingUser.fromJson(json['user'] ?? {}),
    );
  }
}

class FlashCravingUser {
  final String id;
  final String firstName;
  final String avatar;
  final int age;
  final String? gender;
  final String? address;
  final String agoraUsername;

  FlashCravingUser({
    required this.id,
    required this.firstName,
    required this.avatar,
    required this.age,
    this.gender,
    this.address,
    this.agoraUsername = '',
  });

  factory FlashCravingUser.fromJson(Map<String, dynamic> json) {
    final pictures = json['pictures'] as List?;
    final firstPic = (pictures != null && pictures.isNotEmpty) ? pictures[0]['url'] : '';

    return FlashCravingUser(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      firstName: json['firstName'] ?? 'Craver',
      avatar: firstPic.isNotEmpty ? firstPic : (json['verificationSelfie'] ?? json['avatar'] ?? ''),
      age: json['age'] ?? 25,
      gender: json['gender'],
      address: json['address'],
      agoraUsername: json['agoraUsername']?.toString() ?? '',
    );
  }
}
