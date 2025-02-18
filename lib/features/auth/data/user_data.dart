import 'dart:convert';

class UserData {
  final String id;
  final String firstName;
  final String lastName;
  final String? googleId;
  final String email;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final String accountType;
  final String accountStatus;
  final String? profilePic;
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
  final Location location;
  final String objective;
  final double preferredDistance;
  final List<Picture> pictures;
  final List<OnboardingResponse> onboardingResponses;
  final String address;
  final String? agoraUsername;
  final DateTime dob;
  final String gender;

  UserData({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.googleId,
    required this.email,
    required this.isEmailVerified,
    required this.isPhoneVerified,
    required this.accountType,
    required this.accountStatus,
    this.profilePic,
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
    required this.location,
    required this.objective,
    required this.preferredDistance,
    required this.pictures,
    required this.onboardingResponses,
    required this.address,
    this.agoraUsername,
    required this.dob,
    required this.gender,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['_id'],
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      googleId: json['googleId'],
      email: json['email'] ?? '',
      isEmailVerified: json['isEmailVerified'] ?? false,
      isPhoneVerified: json['isPhoneVerified'] ?? false,
      accountType: json['accountType'] ?? 'user',
      accountStatus: json['accountStatus'] ?? 'active',
      profilePic: json['profilePic'],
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
      interests: List<String>.from(json['interests']?.map((x) => x.toString()) ?? []),
      location: Location.fromJson(json['location']),
      objective: json['objective'] ?? '',
      preferredDistance: (json['preferredDistance'] as num?)?.toDouble() ?? 0.0,
      pictures: List<Picture>.from(json['pictures']?.map((x) => Picture.fromJson(x)) ?? []),
      onboardingResponses: List<OnboardingResponse>.from(
          json['onboardingResponses']?.map((x) => OnboardingResponse.fromJson(x)) ?? []),
      address: json['address'] ?? '',
      agoraUsername: json['agoraUsername'],
      dob: DateTime.parse(json['dob']),
      gender: json['gender'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'firstName': firstName,
    'lastName': lastName,
    'googleId': googleId,
    'email': email,
    'isEmailVerified': isEmailVerified,
    'isPhoneVerified': isPhoneVerified,
    'accountType': accountType,
    'accountStatus': accountStatus,
    'profilePic': profilePic,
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
    'location': location.toJson(),
    'objective': objective,
    'preferredDistance': preferredDistance,
    'pictures': List<dynamic>.from(pictures.map((x) => x.toJson())),
    'onboardingResponses': List<dynamic>.from(onboardingResponses.map((x) => x.toJson())),
    'address': address,
    'agoraUsername': agoraUsername,
    'dob': dob.toIso8601String(),
    'gender': gender,
  };
}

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

  factory OnboardingResponse.fromJson(Map<String, dynamic> json) => OnboardingResponse(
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