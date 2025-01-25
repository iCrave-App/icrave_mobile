abstract class AuthRepo {

  setAuthenticationToken(String? authenticationToken, String? refreshToken);

  phoneLogin(Map<String, dynamic> payload);

  verifyPhone(Map<String, dynamic> payload);

  logOut(Map<String, dynamic> payload);

  googleAuth(Map<String, dynamic> payload);

  refreshToken(Map<String, dynamic> payload);

  resendEmailVerification(Map<String, dynamic> payload);

}
