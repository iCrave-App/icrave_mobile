class CraveEndpoints{

  static String baseurl = "";

  //auth
  static String register = "$baseurl/auth/register";
  static String login = "$baseurl/auth/register";
  static String loginGoogle = "$baseurl/auth/google";
  static String verifyEmail = "$baseurl/auth/verify-email";
  static String resendEmailVerification = "$baseurl/auth/resend-verification-email";
  static String logout = "$baseurl/auth/logout";
  static String refreshToken = "$baseurl/auth/refresh";

  //Profile

  static String user= "$baseurl/users";
  static String updatePushToken = "$baseurl/users/pushToken";
  static String userProfile = "$baseurl/users/profile";

  //common
  static String states = "$baseurl/common/data/states";




}