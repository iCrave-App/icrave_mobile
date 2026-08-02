// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class UserData {
  final String id;
  final String firstName;
  final String? googleId;
  final String email;
  final DateTime? dob;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isVerified;
  final String accountType;
  final String accountStatus;
  final String? country;
  final bool hasCompletedProfile;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastLoginAt;
  final DateTime lastActive;
  final String phoneNumber;
  final String countryCode;
  final String partPhoneNumber;
  final bool deleted;
  final List<String> interests;
  final List<String> physicalAppearance;
  final String objective;
  final double preferredDistance;
  final List<Picture> pictures;
  final List<OnboardingResponse> onboardingResponses;
  final String address;
  final String? agoraUsername;
  String? rtmToken;
  String? rtcToken;
  final String gender;
  final String? bio;

  final Location? location;
  final String? pushToken;
  final String verificationStatus;
  final String? verificationSelfie;
  final int verificationRejectionCount;
  final String? voiceBioUrl;
  final int voiceBioDuration;

  UserData({
    required this.rtmToken,
    required this.rtcToken,
    required this.id,
    required this.firstName,
    this.googleId,
    required this.email,
    required this.dob,
    required this.isEmailVerified,
    required this.isPhoneVerified,
    required this.isVerified,
    required this.accountType,
    required this.accountStatus,
    this.country,
    required this.hasCompletedProfile,
    required this.createdAt,
    required this.updatedAt,
    required this.lastLoginAt,
    required this.lastActive,
    required this.phoneNumber,
    required this.countryCode,
    required this.partPhoneNumber,
    required this.deleted,
    required this.interests,
    required this.physicalAppearance,
    required this.objective,
    required this.preferredDistance,
    required this.pictures,
    required this.onboardingResponses,
    required this.address,
    this.agoraUsername,
    required this.gender,
    this.bio,
    this.location,
    this.pushToken,
    required this.verificationStatus,
    this.verificationSelfie,
    required this.verificationRejectionCount,
    this.voiceBioUrl,
    this.voiceBioDuration = 0,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['_id'],
      firstName: json['firstName'] ?? '',
      googleId: json['googleId'],
      email: json['email'] ?? '',
      dob: json['dob'] != null ? DateTime.tryParse(json['dob']) : null,
      isEmailVerified: json['isEmailVerified'] ?? false,
      isPhoneVerified: json['isPhoneVerified'] ?? false,
      isVerified: json['isVerified'] ?? false,
      accountType: json['accountType'] ?? 'user',
      accountStatus: json['accountStatus'] ?? 'active',
      country: json['country'],
      hasCompletedProfile: json['hasCompletedProfile'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      lastLoginAt: DateTime.parse(json['lastLoginAt']),
      lastActive: DateTime.parse(json['lastActive']),
      phoneNumber: json['phoneNumber'] ?? '',
      countryCode: json['countryCode'] ?? '',
      partPhoneNumber: json['partPhoneNumber'] ?? '',
      deleted: json['deleted'] ?? false,
      interests:
          List<String>.from(json['interests']?.map((x) => x.toString()) ?? []),
      physicalAppearance: List<String>.from(
          json['physicalAppearance']?.map((x) => x.toString()) ?? []),
      objective: json['objective'] ?? '',
      preferredDistance: (json['preferredDistance'] as num?)?.toDouble() ?? 0.0,
      pictures: List<Picture>.from(
          json['pictures']?.map((x) => Picture.fromJson(x)) ?? []),
      onboardingResponses: List<OnboardingResponse>.from(
          json['onboardingResponses']
                  ?.map((x) => OnboardingResponse.fromJson(x)) ??
              []),
      address: json['address'] ?? '',
      agoraUsername: json['agoraUsername'],
      gender: json['gender'] ?? '',
      rtmToken: json['rtmToken'] ?? '',
      rtcToken: json['rtcToken'] ?? '',
      bio: json['bio'],
      location:
          json['location'] != null ? Location.fromJson(json['location']) : null,
      pushToken: json['pushToken'],
      verificationStatus: json['verificationStatus'] ?? 'none',
      verificationSelfie: json['verificationSelfie'],
      verificationRejectionCount: json['verificationRejectionCount'] ?? 0,
      voiceBioUrl: json['voiceBioUrl'],
      voiceBioDuration: json['voiceBioDuration'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'firstName': firstName,
        'googleId': googleId,
        'email': email,
        'dob': dob?.toIso8601String(),
        'isEmailVerified': isEmailVerified,
        'isPhoneVerified': isPhoneVerified,
        'isVerified': isVerified,
        'accountType': accountType,
        'accountStatus': accountStatus,
        'country': country,
        'hasCompletedProfile': hasCompletedProfile,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'lastLoginAt': lastLoginAt.toIso8601String(),
        'lastActive': lastActive.toIso8601String(),
        'phoneNumber': phoneNumber,
        'countryCode': countryCode,
        'partPhoneNumber': partPhoneNumber,
        'deleted': deleted,
        'interests': interests,
        'physicalAppearance': physicalAppearance,
        'objective': objective,
        'rtmToken': rtmToken,
        'rtcToken': rtcToken,
        'agoraUsername': agoraUsername,
        'preferredDistance': preferredDistance,
        'pictures': List<dynamic>.from(pictures.map((x) => x.toJson())),
        'onboardingResponses':
            List<dynamic>.from(onboardingResponses.map((x) => x.toJson())),
        'address': address,
        'gender': gender,
        'bio': bio,
        'dob': dob?.toIso8601String(),
        'location': location?.toJson(),
        'pushToken': pushToken,
        'verificationStatus': verificationStatus,
        'verificationSelfie': verificationSelfie,
        'verificationRejectionCount': verificationRejectionCount,
        'voiceBioUrl': voiceBioUrl,
        'voiceBioDuration': voiceBioDuration,
      };

  factory UserData.empty() => UserData(
        id: '',
        firstName: '',
        googleId: null,
        email: '',
        dob: null,
        isEmailVerified: false,
        isPhoneVerified: false,
        isVerified: false,
        accountType: '',
        accountStatus: '',
        country: null,
        hasCompletedProfile: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
        lastActive: DateTime.now(),
        phoneNumber: '',
        countryCode: '',
        partPhoneNumber: '',
        deleted: false,
        interests: [],
        physicalAppearance: [],
        objective: '',
        preferredDistance: 0.0,
        pictures: [],
        onboardingResponses: [],
        address: '',
        agoraUsername: null,
        rtmToken: null,
        rtcToken: null,
        gender: '',
        bio: null,
        location: null,
        pushToken: null,
        verificationStatus: 'none',
        verificationSelfie: null,
        verificationRejectionCount: 0,
        voiceBioUrl: null,
        voiceBioDuration: 0,
      );

  UserData copyWith({
    String? id,
    String? firstName,
    String? googleId,
    String? email,
    DateTime? dob,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    bool? isVerified,
    String? accountType,
    String? accountStatus,
    String? country,
    bool? hasCompletedProfile,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
    DateTime? lastActive,
    String? phoneNumber,
    String? countryCode,
    String? partPhoneNumber,
    bool? deleted,
    List<String>? interests,
    List<String>? physicalAppearance,
    String? objective,
    double? preferredDistance,
    List<Picture>? pictures,
    List<OnboardingResponse>? onboardingResponses,
    String? address,
    String? agoraUsername,
    String? rtmToken,
    String? rtcToken,
    String? gender,
    String? bio,
    Location? location,
    String? pushToken,
    String? verificationStatus,
    String? verificationSelfie,
    int? verificationRejectionCount,
    String? voiceBioUrl,
    int? voiceBioDuration,
  }) {
    return UserData(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      googleId: googleId ?? this.googleId,
      email: email ?? this.email,
      dob: dob ?? this.dob,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isVerified: isVerified ?? this.isVerified,
      accountType: accountType ?? this.accountType,
      accountStatus: accountStatus ?? this.accountStatus,
      country: country ?? this.country,
      hasCompletedProfile: hasCompletedProfile ?? this.hasCompletedProfile,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      lastActive: lastActive ?? this.lastActive,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      countryCode: countryCode ?? this.countryCode,
      partPhoneNumber: partPhoneNumber ?? this.partPhoneNumber,
      deleted: deleted ?? this.deleted,
      interests: interests ?? this.interests,
      physicalAppearance: physicalAppearance ?? this.physicalAppearance,
      objective: objective ?? this.objective,
      preferredDistance: preferredDistance ?? this.preferredDistance,
      pictures: pictures ?? this.pictures,
      onboardingResponses: onboardingResponses ?? this.onboardingResponses,
      address: address ?? this.address,
      agoraUsername: agoraUsername ?? this.agoraUsername,
      rtmToken: rtmToken ?? this.rtmToken,
      rtcToken: rtcToken ?? this.rtcToken,
      gender: gender ?? this.gender,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      pushToken: pushToken ?? this.pushToken,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationSelfie: verificationSelfie ?? this.verificationSelfie,
      verificationRejectionCount: verificationRejectionCount ?? this.verificationRejectionCount,
      voiceBioUrl: voiceBioUrl ?? this.voiceBioUrl,
      voiceBioDuration: voiceBioDuration ?? this.voiceBioDuration,
    );
  }

  int? get age {
    if (dob == null) return null;

    final today = DateTime.now();
    int age = today.year - dob!.year;

    // Check if birthday hasn't occurred yet this year
    if (today.month < dob!.month ||
        (today.month == dob!.month && today.day < dob!.day)) {
      age--;
    }

    return age;
  }
}

class Location {
  final String type;
  final List<double> coordinates;

  Location({
    required this.type,
    required this.coordinates,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      type: json['type'] ?? 'Point',
      coordinates: List<double>.from(
          json['coordinates']?.map((x) => x.toDouble()) ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'coordinates': coordinates,
      };
}
/*
class Location {
  final String type;
  final List<double> coordinates;

  Location({
    required this.type,
    required this.coordinates,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    type: json['type'] ?? 'Point',
    coordinates: List<double>.from(json['coordinates']?.map((x) => x.toDouble()) ?? []),
  );

  Map<String, dynamic> toJson() => {
    'type': type,
    'coordinates': coordinates,
  };
}
 */

class Picture {
  final String url;
  final int order;
  final bool current;

  Picture({
    required this.url,
    required this.order,
    required this.current,
  });

  factory Picture.fromJson(Map<String, dynamic> json) => Picture(
        url: json['url'] ?? '',
        order: json['order'] ?? 0,
        current: json['current'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'url': url,
        'order': order,
        'current': current,
      };
}

class OnboardingResponse {
  final String answer;
  final String category;
  final String id;

  OnboardingResponse({
    required this.answer,
    required this.category,
    required this.id,
  });

  factory OnboardingResponse.fromJson(Map<String, dynamic> json) =>
      OnboardingResponse(
        answer: json['answer'] ?? '',
        category: json['category'] ?? '',
        id: json['_id'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'answer': answer,
        'category': category,
        '_id': id,
      };
}
