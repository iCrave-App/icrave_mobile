class TokenData {
   String? accessToken;
   String? refreshToken;


   TokenData.fromJson(Map<String, dynamic> json) {
     accessToken= json['accessToken'] ?? " ";
     refreshToken= json['refreshToken'] ?? "";
  }

  // Method to convert the instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}