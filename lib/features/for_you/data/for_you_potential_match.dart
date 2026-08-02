import 'dart:convert';

class ForYouPotentialMatch {
  final String id;
  final String matchUserId;
  final int interestOverlap;
  final double matchScore;
  final num questionCompatibility;
  final int distance;
  final String matchType;
  final Profile profile;

  ForYouPotentialMatch({
    required this.id,
    required this.matchUserId,
    required this.interestOverlap,
    required this.matchScore,
    required this.questionCompatibility,
    required this.distance,
    required this.matchType,
    required this.profile,
  });

  factory ForYouPotentialMatch.fromJson(Map<String, dynamic> json) {
    return ForYouPotentialMatch(
      id: json['_id'],
      matchUserId: json['matchUserId'],
      interestOverlap: json['interestOverlap'],
      matchScore: (json['matchScore'] as num).toDouble(),
      questionCompatibility: json['questionCompatibility'],
      distance: json['distance'],
      matchType: json['matchType'],
      profile: Profile.fromJson(json['profile']),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'matchUserId': matchUserId,
        'interestOverlap': interestOverlap,
        'matchScore': matchScore,
        'questionCompatibility': questionCompatibility,
        'distance': distance,
        'matchType': matchType,
        'profile': profile.toJson(),
      };

  ForYouPotentialMatch copyWith({
    String? id,
    String? matchUserId,
    int? interestOverlap,
    double? matchScore,
    num? questionCompatibility,
    int? distance,
    String? matchType,
    Profile? profile,
  }) {
    return ForYouPotentialMatch(
      id: id ?? this.id,
      matchUserId: matchUserId ?? this.matchUserId,
      interestOverlap: interestOverlap ?? this.interestOverlap,
      matchScore: matchScore ?? this.matchScore,
      questionCompatibility: questionCompatibility ?? this.questionCompatibility,
      distance: distance ?? this.distance,
      matchType: matchType ?? this.matchType,
      profile: profile ?? this.profile,
    );
  }
}

class Profile {
  final String id;
  final String firstName;
  final String? bio;
  final String agoraUsername;
  final String address;
  final List<Picture> pictures;
  final int age;
  final bool isVerified;

  Profile({
    required this.id,
    required this.firstName,
    this.bio,
    required this.agoraUsername,
    required this.address,
    required this.pictures,
    required this.age,
    this.isVerified = false,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['_id'],
      firstName: json['firstName'],
      bio: json['bio'],
      agoraUsername: json['agoraUsername'],
      address: json['address'],
      pictures: (json['pictures'] as List)
          .map((item) => Picture.fromJson(item))
          .toList(),
      age: json['age'],
      isVerified: json['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'firstName': firstName,
        'bio': bio,
        'agoraUsername': agoraUsername,
        'address': address,
        'pictures': pictures.map((e) => e.toJson()).toList(),
        'age': age,
        'isVerified': isVerified,
      };

  Profile copyWith({
    String? id,
    String? firstName,
    String? bio,
    String? agoraUsername,
    String? address,
    List<Picture>? pictures,
    int? age,
    bool? isVerified,
  }) {
    return Profile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      bio: bio ?? this.bio,
      agoraUsername: agoraUsername ?? this.agoraUsername,
      address: address ?? this.address,
      pictures: pictures ?? this.pictures,
      age: age ?? this.age,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

class Picture {
  final String url;
  final bool current;
  final int order;

  Picture({
    required this.url,
    required this.current,
    required this.order,
  });

  factory Picture.fromJson(Map<String, dynamic> json) {
    return Picture(
      url: json['url'],
      current: json['current'],
      order: json['order'],
    );
  }

  Map<String, dynamic> toJson() => {
        'url': url,
        'current': current,
        'order': order,
      };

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
}

class Metadata {
  final int total;
  final int perPage;
  final int page;
  final int lastPage;

  Metadata({
    required this.total,
    required this.perPage,
    required this.page,
    required this.lastPage,
  });

  factory Metadata.fromJson(Map<String, dynamic> json) {
    return Metadata(
      total: json['total'],
      perPage: json['perPage'],
      page: json['page'],
      lastPage: json['lastPage'],
    );
  }

  Map<String, dynamic> toJson() => {
        'total': total,
        'perPage': perPage,
        'page': page,
        'lastPage': lastPage,
      };

  Metadata copyWith({
    int? total,
    int? perPage,
    int? page,
    int? lastPage,
  }) {
    return Metadata(
      total: total ?? this.total,
      perPage: perPage ?? this.perPage,
      page: page ?? this.page,
      lastPage: lastPage ?? this.lastPage,
    );
  }
}
