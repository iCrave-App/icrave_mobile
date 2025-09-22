// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'blind_date_response.dart';

class BlindDateDetails {
  final String id;
  final BlindDateInfo blindDateInfo;
  final MatchResult result;

  BlindDateDetails({
    required this.id,
    required this.blindDateInfo,
    required this.result,
  });

  factory BlindDateDetails.fromJson(Map<String, dynamic> json) {
    return BlindDateDetails(
      id: json['_id'],
      blindDateInfo: BlindDateInfo.fromJson(json['blindDateInfo']),
      result: MatchResult.fromJson(json['result']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'blindDateInfo': blindDateInfo.toJson(),
      'result': result.toJson(),
    };
  }

  BlindDateDetails copyWith({
    String? id,
    BlindDateInfo? blindDateInfo,
    MatchResult? result,
  }) {
    return BlindDateDetails(
      id: id ?? this.id,
      blindDateInfo: blindDateInfo ?? this.blindDateInfo,
      result: result ?? this.result,
    );
  }

  @override
  String toString() =>
      'BlindDateDetails(id: $id, blindDateInfo: $blindDateInfo, result: $result)';
}

class BlindDateInfo {
  final String id;
  final String status;
  final Preferences preferences;
  final String createdAt;

  BlindDateInfo({
    required this.id,
    required this.status,
    required this.preferences,
    required this.createdAt,
  });

  factory BlindDateInfo.fromJson(Map<String, dynamic> json) {
    return BlindDateInfo(
      id: json['_id'],
      status: json['status'],
      preferences: Preferences.fromJson(json['preferences']),
      createdAt: json['createdAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'status': status,
      'preferences': preferences.toJson(),
      'createdAt': createdAt,
    };
  }

  BlindDateInfo copyWith({
    String? id,
    String? status,
    Preferences? preferences,
    String? createdAt,
  }) {
    return BlindDateInfo(
      id: id ?? this.id,
      status: status ?? this.status,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'BlindDateInfo(id: $id, status: $status, preferences: $preferences, createdAt: $createdAt)';
}

class MatchResult {
  final List<Matche> matches;
  final int matchCount;

  MatchResult({
    required this.matches,
    required this.matchCount,
  });

  factory MatchResult.fromJson(Map<String, dynamic> json) {
    return MatchResult(
      matches:
          List<Matche>.from(json['matches'].map((x) => Matche.fromJson(x))),
      matchCount: json['matchCount'],
    );
  }

  Map<String, dynamic> toJson() => {
        'matches': matches.map((x) => x.toJson()).toList(),
        'matchCount': matchCount,
      };

  @override
  String toString() => 'MatchResult(matches: $matches, matchCount: $matchCount)';
}

class Matche {
  final String id;
  final MatchProfile profile;

  Matche({
    required this.id,
    required this.profile,
  });

  factory Matche.fromJson(Map<String, dynamic> json) {
    return Matche(
      id: json['_id'],
      profile: MatchProfile.fromJson(json['profile']),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'profile': profile.toJson(),
      };

  @override
  String toString() => 'Matche(id: $id, profile: $profile)';

  Matche copyWith({
    String? id,
    MatchProfile? profile,
  }) {
    return Matche(
      id: id ?? this.id,
      profile: profile ?? this.profile,
    );
  }
}

class MatchProfile {
  final String id;
  final String firstName;
  final String? bio;
  final List<MatchPicture> pictures;
  final String agoraUsername;
  final int age;
  final int distance;
  final int compatibilityScore;
  final bool viewed;

  MatchProfile({
    required this.id,
    required this.firstName,
    required this.bio,
    required this.pictures,
    required this.agoraUsername,
    required this.age,
    required this.distance,
    required this.compatibilityScore,
    required this.viewed,
  });

  factory MatchProfile.fromJson(Map<String, dynamic> json) {
    return MatchProfile(
      id: json['_id'],
      firstName: json['firstName'],
      bio: json['bio'],
      pictures: List<MatchPicture>.from(
          json['pictures'].map((x) => MatchPicture.fromJson(x))),
      agoraUsername: json['agoraUsername'],
      age: json['age'],
      distance: json['distance'],
      compatibilityScore: json['compatibilityScore'],
      viewed: json['viewed'],
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'firstName': firstName,
        'bio': bio,
        'pictures': pictures.map((x) => x.toJson()).toList(),
        'agoraUsername': agoraUsername,
        'age': age,
        'distance': distance,
        'compatibilityScore': compatibilityScore,
        'viewed': viewed,
      };

  @override
  String toString() => 'MatchProfile($firstName, $age, score: $compatibilityScore)';

  MatchProfile copyWith({
    String? id,
    String? firstName,
    String? bio,
    List<MatchPicture>? pictures,
    String? agoraUsername,
    int? age,
    int? distance,
    int? compatibilityScore,
    bool? viewed,
  }) {
    return MatchProfile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      bio: bio ?? this.bio,
      pictures: pictures ?? this.pictures,
      agoraUsername: agoraUsername ?? this.agoraUsername,
      age: age ?? this.age,
      distance: distance ?? this.distance,
      compatibilityScore: compatibilityScore ?? this.compatibilityScore,
      viewed: viewed ?? this.viewed,
    );
  }
}

class MatchPicture {
  final String url;
  final int order;
  final bool current;

  MatchPicture({
    required this.url,
    required this.order,
    required this.current,
  });

  factory MatchPicture.fromJson(Map<String, dynamic> json) {
    return MatchPicture(
      url: json['url'],
      order: json['order'],
      current: json['current'],
    );
  }

  Map<String, dynamic> toJson() => {
        'url': url,
        'order': order,
        'current': current,
      };

  @override
  String toString() => 'MatchPicture(order: $order, current: $current)';
}
