abstract class AuthService {

  phoneLogin(Map<String, dynamic> payload);

  verifyPhone(Map<String, dynamic> payload);

  logOut(
    // Map<String, dynamic> payload
    
    );

  socialAuth(String endpoint, Map<String, dynamic> payload);

  refreshToken(Map<String, dynamic> payload);

  resendEmailVerification(Map<String, dynamic> payload);

  updatePushToken(Map<String, dynamic> payload);

}
