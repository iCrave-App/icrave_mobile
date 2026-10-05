import 'dart:convert';

class PotentialMatch {
  final String id;
  final String matchUserId;
  final int interestOverlap;
  final double matchScore;
  final num questionCompatibility;
  final int distance;
  final Profile profile;



  PotentialMatch({
    required this.id,
    required this.matchUserId,
    required this.interestOverlap,
    required this.matchScore,
    required this.questionCompatibility,
    required this.distance,
    required this.profile,
  });

  // From JSON
  factory PotentialMatch.fromJson(Map<String, dynamic> json) {
    final profileData = json["profile"] is Map<String, dynamic>
        ? json["profile"] as Map<String, dynamic>
        : json;
    return PotentialMatch(
      id: json["_id"]?.toString() ?? json["id"]?.toString() ?? '',
      matchUserId: json["matchUserId"]?.toString() ?? json["_id"]?.toString() ?? json["id"]?.toString() ?? '',
      interestOverlap: (json["interestOverlap"] as num?)?.toInt() ?? 0,
      matchScore: (json["matchScore"] as num?)?.toDouble() ?? 0.0,
      questionCompatibility: (json["questionCompatibility"] as num?) ?? 0,
      distance: (json["distance"] as num?)?.toInt() ?? 0,
      profile: Profile.fromJson(profileData),
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "matchUserId": matchUserId,
      "interestOverlap": interestOverlap,
      "matchScore": matchScore,
      "questionCompatibility": questionCompatibility,
      "distance": distance,
      "profile": profile.toJson(),
    };
  }

  // CopyWith method to create modified copies
  PotentialMatch copyWith({
    String? id,
    String? matchUserId,
    int? interestOverlap,
    double? matchScore,
    num? questionCompatibility,
    int? distance,
    Profile? profile,
  }) {
    return PotentialMatch(
      id: id ?? this.id,
      matchUserId: matchUserId ?? this.matchUserId,
      interestOverlap: interestOverlap ?? this.interestOverlap,
      matchScore: matchScore ?? this.matchScore,
      questionCompatibility: questionCompatibility ?? this.questionCompatibility,
      distance: distance ?? this.distance,
      profile: profile ?? this.profile,
    );
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}

// Profile Class
class Profile {
  final String id;
  final String firstName;
  final String agoraUsername;
  final String address;
  final List<Picture> pictures;
  final int age;
  final String? bio;
  final bool isVerified;
  final String? voiceBioUrl;
  final int voiceBioDuration;
  final String? gender;
  final String? objective;
  final List<dynamic> interests;
  final List<dynamic> physicalAppearance;
  final List<dynamic> onboardingResponses;

  Profile({
    required this.id,
    required this.firstName,
    required this.address,
    required this.pictures,
    required this.agoraUsername,
    required this.age,
    this.bio,
    this.isVerified = false,
    this.voiceBioUrl,
    this.voiceBioDuration = 0,
    this.gender,
    this.objective,
    this.interests = const [],
    this.physicalAppearance = const [],
    this.onboardingResponses = const [],
  });

  // From JSON
  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json["_id"]?.toString() ?? json["id"]?.toString() ?? '',
      firstName: json["firstName"]?.toString() ?? '',
      address: json["address"]?.toString() ?? '',
      agoraUsername: json["agoraUsername"]?.toString() ?? '',
      pictures: json["pictures"] is List
          ? (json["pictures"] as List)
              .map((item) => Picture.fromJson(item))
              .toList()
          : [],
      age: (json["age"] as num?)?.toInt() ?? 0,
      bio: json["bio"]?.toString(),
      isVerified: json["isVerified"] ?? false,
      voiceBioUrl: json["voiceBioUrl"]?.toString(),
      voiceBioDuration: (json["voiceBioDuration"] as num?)?.toInt() ?? 0,
      gender: json["gender"]?.toString(),
      objective: json["objective"]?.toString(),
      interests: json["interests"] is List ? (json["interests"] as List) : const [],
      physicalAppearance: json["physicalAppearance"] is List
          ? (json["physicalAppearance"] as List)
          : const [],
      onboardingResponses: json["onboardingResponses"] is List
          ? (json["onboardingResponses"] as List)
          : const [],
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "firstName": firstName,
      "address": address,
      "pictures": pictures.map((item) => item.toJson()).toList(),
      "age": age,
      "agoraUsername": agoraUsername,
      "bio": bio,
      "isVerified": isVerified,
      "voiceBioUrl": voiceBioUrl,
      "voiceBioDuration": voiceBioDuration,
      "gender": gender,
      "objective": objective,
      "interests": interests,
      "physicalAppearance": physicalAppearance,
      "onboardingResponses": onboardingResponses,
    };
  }

  Profile copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? address,
    String? agoraUsername,
    List<Picture>? pictures,
    int? age,
    String? bio,
    bool? isVerified,
    String? voiceBioUrl,
    int? voiceBioDuration,
    String? gender,
    String? objective,
    List<dynamic>? interests,
    List<dynamic>? physicalAppearance,
    List<dynamic>? onboardingResponses,
  }) {
    return Profile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      agoraUsername: agoraUsername ?? this.agoraUsername,
      address: address ?? this.address,
      pictures: pictures ?? this.pictures,
      age: age ?? this.age,
      bio: bio ?? this.bio,
      isVerified: isVerified ?? this.isVerified,
      voiceBioUrl: voiceBioUrl ?? this.voiceBioUrl,
      voiceBioDuration: voiceBioDuration ?? this.voiceBioDuration,
      gender: gender ?? this.gender,
      objective: objective ?? this.objective,
      interests: interests ?? this.interests,
      physicalAppearance: physicalAppearance ?? this.physicalAppearance,
      onboardingResponses: onboardingResponses ?? this.onboardingResponses,
    );
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}

// Picture Class
class Picture {
  final String url;
  final bool current;
  final int order;

  Picture({
    required this.url,
    required this.current,
    required this.order,
  });

  // From JSON
  factory Picture.fromJson(Map<String, dynamic> json) {
    return Picture(
      url: json["url"],
      current: json["current"],
      order: json["order"],
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      "url": url,
      "current": current,
      "order": order,
    };
  }

  Picture copyWith({
    String? url,
    bool? current,
    int? order,
  }) {
    return Picture(
      url: url ?? this.url,
      current: current ?? this.current,
      order: order ?? this.order,
    );
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}
