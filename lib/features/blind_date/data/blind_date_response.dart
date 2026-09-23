class Preferences {
  final String agePreferenceType;
  final int maxDistance;
  final List<String> interests;
  final List<String> personalityTraits;
  final List<String> physicalAppearances;
  final String dateType;
  final List<String> venueType;
  final List<String> proposedDates;

  Preferences({
    required this.agePreferenceType,
    required this.maxDistance,
    required this.interests,
    required this.personalityTraits,
    required this.physicalAppearances,
    required this.dateType,
    required this.venueType,
    required this.proposedDates,
  });

  factory Preferences.fromJson(Map<String, dynamic> json) {
    return Preferences(
      agePreferenceType: json['agePreferenceType'] ?? '',
      maxDistance: (json['maxDistance'] as num?)?.toInt() ?? 0,
      interests: (json['interests'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      personalityTraits: (json['personalityTraits'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      physicalAppearances: (json['physicalAppearances'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      dateType: json['dateType'] ?? '',
      venueType: (json['venueType'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      proposedDates: (json['proposedDates'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'agePreferenceType': agePreferenceType,
      'maxDistance': maxDistance,
      'interests': interests,
      'personalityTraits': personalityTraits,
      'physicalAppearances': physicalAppearances,
      'dateType': dateType,
      'venueType': venueType,
      'proposedDates': proposedDates,
    };
  }

  Preferences copyWith({
    String? agePreferenceType,
    int? maxDistance,
    List<String>? interests,
    List<String>? personalityTraits,
    List<String>? physicalAppearances,
    String? dateType,
    List<String>? venueType,
    List<String>? proposedDates,
  }) {
    return Preferences(
      agePreferenceType: agePreferenceType ?? this.agePreferenceType,
      maxDistance: maxDistance ?? this.maxDistance,
      interests: interests ?? this.interests,
      personalityTraits: personalityTraits ?? this.personalityTraits,
      physicalAppearances: physicalAppearances ?? this.physicalAppearances,
      dateType: dateType ?? this.dateType,
      venueType: venueType ?? this.venueType,
      proposedDates: proposedDates ?? this.proposedDates,
    );
  }

  @override
  String toString() {
    return 'Preferences(agePreferenceType: $agePreferenceType, maxDistance: $maxDistance, interests: $interests, personalityTraits: $personalityTraits, physicalAppearances: $physicalAppearances, dateType: $dateType, venueType: $venueType, proposedDates: $proposedDates)';
  }
}

class BlindDateRes {
  final String id;
  final String requesterId;
  final Preferences preferences;
  final String status;
  final List<String> rejectedMatches;
  final bool processingStarted;
  final List<String> suggestedMatches;
  final String createdAt;
  final String updatedAt;

  BlindDateRes({
    required this.id,
    required this.requesterId,
    required this.preferences,
    required this.status,
    required this.rejectedMatches,
    required this.processingStarted,
    required this.suggestedMatches,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BlindDateRes.fromJson(Map<String, dynamic> json) {
    return BlindDateRes(
      id: json['_id'] ?? json['id'] ?? '',
      requesterId: json['requesterId'] is Map ? (json['requesterId']['_id'] ?? json['requesterId']['id'] ?? '') : (json['requesterId'] ?? ''),
      preferences: json['preferences'] != null ? Preferences.fromJson(json['preferences']) : Preferences(agePreferenceType: '', maxDistance: 0, interests: [], personalityTraits: [], physicalAppearances: [], dateType: '', venueType: [], proposedDates: []),
      status: json['status'] ?? 'PENDING',
      rejectedMatches: (json['rejectedMatches'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      processingStarted: json['processingStarted'] ?? false,
      suggestedMatches: (json['suggestedMatches'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'requesterId': requesterId,
      'preferences': preferences.toJson(),
      'status': status,
      'rejectedMatches': rejectedMatches,
      'processingStarted': processingStarted,
      'suggestedMatches': suggestedMatches,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  BlindDateRes copyWith({
    String? id,
    String? requesterId,
    Preferences? preferences,
    String? status,
    List<String>? rejectedMatches,
    bool? processingStarted,
    List<String>? suggestedMatches,
    String? createdAt,
    String? updatedAt,
  }) {
    return BlindDateRes(
      id: id ?? this.id,
      requesterId: requesterId ?? this.requesterId,
      preferences: preferences ?? this.preferences,
      status: status ?? this.status,
      rejectedMatches: rejectedMatches ?? this.rejectedMatches,
      processingStarted: processingStarted ?? this.processingStarted,
      suggestedMatches: suggestedMatches ?? this.suggestedMatches,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'BlindDateRes(id: $id, requesterId: $requesterId, preferences: $preferences, status: $status, rejectedMatches: $rejectedMatches, processingStarted: $processingStarted, suggestedMatches: $suggestedMatches, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}


class MatchUserProfile {
  final String id;
  final String firstName;
  final String objective;
  final String gender;
  final String? bio;
  final String agoraUsername;
  final int age;
  final String address;
  final List<Picture> pictures;

  MatchUserProfile({
    required this.id,
    required this.firstName,
    required this.objective,
    required this.gender,
    this.bio,
    required this.agoraUsername,
    required this.age,
    required this.address,
    required this.pictures,
  });

  factory MatchUserProfile.fromJson(Map<String, dynamic> json) {
    return MatchUserProfile(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      objective: json['objective'] ?? '',
      gender: json['gender'] ?? '',
      bio: json['bio'],
      agoraUsername: json['agoraUsername'] ?? '',
      age: json['age'] ?? 0,
      address: json['address'] ?? '',
      pictures: (json['pictures'] as List<dynamic>?)
              ?.map((e) => Picture.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'objective': objective,
      'gender': gender,
      'bio': bio,
      'agoraUsername': agoraUsername,
      'age': age,
      'address': address,
      'pictures': pictures.map((e) => e.toJson()).toList(),
    };
  }

  MatchUserProfile copyWith({
    String? id,
    String? firstName,
    String? objective,
    String? gender,
    String? bio,
    String? agoraUsername,
    int? age,
    String? address,
    List<Picture>? pictures,
  }) {
    return MatchUserProfile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      objective: objective ?? this.objective,
      gender: gender ?? this.gender,
      bio: bio ?? this.bio,
      agoraUsername: agoraUsername ?? this.agoraUsername,
      age: age ?? this.age,
      address: address ?? this.address,
      pictures: pictures ?? this.pictures,
    );
  }

  @override
  String toString() {
    return 'MatchUserProfile(id: $id, firstName: $firstName, '
        'objective: $objective, gender: $gender, bio: $bio, '
        'agoraUsername: $agoraUsername, age: $age, '
        'address: $address, pictures: $pictures)';
  }
}

class Picture {
  final String url;
  final int order;
  final bool current;

  Picture({
    required this.url,
    required this.order,
    required this.current,
  });

  factory Picture.fromJson(Map<String, dynamic> json) {
    return Picture(
      url: json['url'] ?? '',
      order: json['order'] ?? 0,
      current: json['current'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'order': order,
      'current': current,
    };
  }

  Picture copyWith({
    String? url,
    int? order,
    bool? current,
  }) {
    return Picture(
      url: url ?? this.url,
      order: order ?? this.order,
      current: current ?? this.current,
    );
  }

  @override
  String toString() {
    return 'Picture(url: $url, order: $order, current: $current)';
  }
}
