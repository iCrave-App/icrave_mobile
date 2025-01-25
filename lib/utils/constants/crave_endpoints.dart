class CraveEndpoints{

  static String baseurl = "https://icrave-backend.onrender.com/api$version";
  static String version="/v1";

  //auth
  static String register = "$baseurl/auth/register";
  static String phoneLogin = "$baseurl/auth/phone/login";
  static String verifyPhone = "$baseurl/auth/phone/verify";
  static String googleAuth = "$baseurl/auth/google";
  static String verifyEmail = "$baseurl/auth/verify-email";
  static String resendEmailVerification = "$baseurl/auth/resend-verification-email";
  static String logout = "$baseurl/auth/logout";
  static String refreshToken = "$baseurl/auth/refresh";

  //Profile

  static String user= "$baseurl/users";
  static String onboardingInterests="$baseurl/users/profile/interests";
  static String onboardingQuestions="$baseurl/users/profile/onboarding-questions?category=lifestyle";
  static String completeProfileSetup="$baseurl/users/profile/setup";

  static String updatePushToken = "$baseurl/users/pushToken";
  static String userProfile = "$baseurl/users/profile";
  static String userToken= "$baseurl/users/token";
  static String userRtmToken= "$baseurl/users/token/rtm";
  static String userRtcToken= "$baseurl/users/token/rtc";


  //common
  static String states = "$baseurl/common/data/states";




}