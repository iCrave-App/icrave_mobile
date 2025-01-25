import 'dart:convert';

class UserData {
  final String id;
  final String firstName;
  final String lastName;
  final String googleId;
  final String email;
  final bool isEmailVerified;
  final String accountType;
  final String accountStatus;
  final String profilePic;
  final String country;
  final bool hasCompletedProfile;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastLoginAt;
  final String phoneNumber;
  final String countryCode;
  final String partPhoneNumber;
  final bool deleted;

  UserData({
    required this.id,
    this.firstName = '',  // Default to empty string if null
    this.lastName = '',   // Default to empty string if null
    this.googleId = '',   // Default to empty string if null
    this.email = '',      // Default to empty string if null
    required this.isEmailVerified,
    required this.accountType,
    required this.accountStatus,
    this.profilePic = '', // Default to empty string if null
    this.country = '',    // Default to empty string if null
    required this.hasCompletedProfile,
    required this.createdAt,
    required this.updatedAt,
    required this.lastLoginAt,
    required this.phoneNumber,
    required this.countryCode,
    required this.partPhoneNumber,
    required this.deleted,
  });

  // Factory constructor to create a User instance from JSON
  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['_id'],
      firstName: json['firstName'] ?? '',  // Default to empty string if null
      lastName: json['lastName'] ?? '',    // Default to empty string if null
      googleId: json['googleId'] ?? '',    // Default to empty string if null
      email: json['email'] ?? '',          // Default to empty string if null
      isEmailVerified: json['isEmailVerified'],
      accountType: json['accountType'],
      accountStatus: json['accountStatus'],
      profilePic: json['profilePic'] ?? '', // Default to empty string if null
      country: json['country'] ?? '',       // Default to empty string if null
      hasCompletedProfile: json['hasCompletedProfile'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      lastLoginAt: DateTime.parse(json['lastLoginAt']),
      phoneNumber: json['phoneNumber'],
      countryCode: json['countryCode'],
      partPhoneNumber: json['partPhoneNumber'],
      deleted: json['deleted'],
    );
  }

  // Method to convert the User instance to a JSON object
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'googleId': googleId,
      'email': email,
      'isEmailVerified': isEmailVerified,
      'accountType': accountType,
      'accountStatus': accountStatus,
      'profilePic': profilePic,
      'country': country,
      'hasCompletedProfile': hasCompletedProfile,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastLoginAt': lastLoginAt.toIso8601String(),
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
      'partPhoneNumber': partPhoneNumber,
      'deleted': deleted,
    };
  }
}
