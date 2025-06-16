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
      agePreferenceType: json['agePreferenceType'],
      maxDistance: json['maxDistance'],
      interests: List<String>.from(json['interests']),
      personalityTraits: List<String>.from(json['personalityTraits']),
      physicalAppearances: List<String>.from(json['physicalAppearances']),
      dateType: json['dateType'],
      venueType: List<String>.from(json['venueType']),
      proposedDates: List<String>.from(json['proposedDates']),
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
      id: json['_id'],
      requesterId: json['requesterId'],
      preferences: Preferences.fromJson(json['preferences']),
      status: json['status'],
      rejectedMatches: List<String>.from(json['rejectedMatches']),
      processingStarted: json['processingStarted'],
      suggestedMatches: List<String>.from(json['suggestedMatches']),
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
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
