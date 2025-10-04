import 'dart:convert';

class MatchResponse {
  final bool isMatch;
  final String token;

  MatchResponse({
    required this.isMatch,
    required this.token,
  });

  // From JSON
  factory MatchResponse.fromJson(Map<String, dynamic> json) {
    return MatchResponse(
      isMatch: json["isMatch"],
      token: json["token"] ?? "",
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      "isMatch": isMatch,
      "token": token,
    };
  }

  // CopyWith method for creating modified copies
  MatchResponse copyWith({
    bool? isMatch,
    String? token,
  }) {
    return MatchResponse(
      isMatch: isMatch ?? this.isMatch,
      token: token ?? this.token,
    );
  }

  @override
  String toString() {
    return jsonEncode(toJson());
  }
}
