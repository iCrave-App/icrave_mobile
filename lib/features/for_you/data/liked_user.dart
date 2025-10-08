class LikedUser {
  final String id;
  final UserProfile profile;
  final double distance;
  final int matchScore;
  final bool isLikedByMe;
  final DateTime likedAt;
  final String interactionType;
  final bool isMatch;

  LikedUser({
    required this.id,
    required this.profile,
    required this.distance,
    required this.matchScore,
    required this.isLikedByMe,
    required this.likedAt,
    required this.interactionType,
    this.isMatch = false,
  });

  factory LikedUser.fromJson(Map<String, dynamic> json) {
    return LikedUser(
      id: json['_id'] ?? '',
      profile: UserProfile.fromJson(json['profile'] ?? {}),
      distance: (json['distance'] ?? 0).toDouble(),
      matchScore: json['matchScore'] ?? 0,
      isLikedByMe: json['isLikedByMe'] ?? false,
      likedAt: DateTime.parse(json['likedAt'] ?? DateTime.now().toIso8601String()),
      interactionType: json['interactionType'] ?? 'like',
      isMatch: json['isMatch'] ?? false,
    );
  }
}

class UserProfile {
  final String firstName;
  final int age;
  final List<UserPicture> pictures;
  final List<String> interests;

  UserProfile({
    required this.firstName,
    required this.age,
    required this.pictures,
    required this.interests,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      firstName: json['firstName'] ?? '',
      age: json['age'] ?? 0,
      pictures: (json['pictures'] as List? ?? [])
          .map((pic) => UserPicture.fromJson(pic))
          .toList(),
      interests: List<String>.from(json['interests'] ?? []),
    );
  }
}

class UserPicture {
  final String url;
  final bool isPrimary;

  UserPicture({
    required this.url,
    this.isPrimary = false,
  });

  factory UserPicture.fromJson(Map<String, dynamic> json) {
    return UserPicture(
      url: json['url'] ?? '',
      isPrimary: json['isPrimary'] ?? false,
    );
  }
}