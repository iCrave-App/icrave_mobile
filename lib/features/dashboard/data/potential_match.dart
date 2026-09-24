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
    return PotentialMatch(
      id: json["_id"],
      matchUserId: json["matchUserId"],
      interestOverlap: json["interestOverlap"],
      matchScore: (json["matchScore"] as num).toDouble(),
      questionCompatibility: json["questionCompatibility"],
      distance: json["distance"],
      profile: Profile.fromJson(json["profile"]),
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
  });

  // From JSON
  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json["_id"],
      firstName: json["firstName"],
      address: json["address"],
      agoraUsername: json["agoraUsername"],
      pictures: (json["pictures"] as List)
          .map((item) => Picture.fromJson(item))
          .toList(),
      age: json["age"],
      bio: json["bio"],
      isVerified: json["isVerified"] ?? false,
      voiceBioUrl: json["voiceBioUrl"]?.toString(),
      voiceBioDuration: (json["voiceBioDuration"] as num?)?.toInt() ?? 0,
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
