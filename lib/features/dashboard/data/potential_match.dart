import 'dart:convert';

class PotentialMatch {
  final String id;
  final String matchUserId;
  final int interestOverlap;
  final double matchScore;
  final int questionCompatibility;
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
    int? questionCompatibility,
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
  final String lastName;
  final String address;
  final List<Picture> pictures;
  final int age;

  Profile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.address,
    required this.pictures,
    required this.age,
  });

  // From JSON
  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json["_id"],
      firstName: json["firstName"],
      lastName: json["lastName"],
      address: json["address"],
      pictures: (json["pictures"] as List)
          .map((item) => Picture.fromJson(item))
          .toList(),
      age: json["age"],
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "firstName": firstName,
      "lastName": lastName,
      "address": address,
      "pictures": pictures.map((item) => item.toJson()).toList(),
      "age": age,
    };
  }

  Profile copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? address,
    List<Picture>? pictures,
    int? age,
  }) {
    return Profile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      address: address ?? this.address,
      pictures: pictures ?? this.pictures,
      age: age ?? this.age,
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
