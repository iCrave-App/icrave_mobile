class CraveEndpoints {
  static String baseUrl = "https://icrave-backend.onrender.com/api$version";
  static String version = "/v1";

  //auth
  static String register = "$baseUrl/auth/register";
  static String phoneLogin = "$baseUrl/auth/phone/login";
  static String verifyPhone = "$baseUrl/auth/phone/verify";
  static String googleLogin = "$baseUrl/auth/social-login/google";
  static String googleRegister = "$baseUrl/auth/social/google";
  static String appleLogin = "$baseUrl/auth/social-login/apple";
  static String appleRegister = "$baseUrl/auth/social/apple";
  static String verifyEmail = "$baseUrl/auth/verify-email";
  static String resendEmailVerification =
      "$baseUrl/auth/resend-verification-email";
  static String logout = "$baseUrl/auth/logout";
  static String refreshToken = "$baseUrl/auth/refresh";

  //Profile

  static String user = "$baseUrl/users";
  static String onboardingInterests = "$baseUrl/users/profile/interests";
  static String onboardingQuestions =
      "$baseUrl/users/profile/onboarding-questions?category=lifestyle";
  static String physicalAppearances =
      "$baseUrl/users/profile/physical-appearances";
  // static String personalities="$baseUrl/users/profile/personalities";
  static String completeProfileSetup = "$baseUrl/users/profile/setup";

  static String updateUserProfile = "$baseUrl/users/profile/update";

  static String updatePushToken = "$baseUrl/users/pushToken";
  static String userProfile = "$baseUrl/users/profile";
  static String userToken = "$baseUrl/users/token";
  static String userRtmToken = "$baseUrl/users/token/rtm";
  static String userRtcToken = "$baseUrl/users/token/rtc";
  
  // Notification Settings
  static String notificationSettings = "$baseUrl/users/notification-settings";
  static String getNotificationSettings = "$baseUrl/users/notification-settings";
  static String updateNotificationSettings = "$baseUrl/users/notification-settings";

  //common
  static String states = "$baseUrl/common/data/states";

  static String getMatchPotentials = "$baseUrl/match/potentials";
  static String getForYouMatchPotentials = "$baseUrl/match/potentials?matchType=for-you";
  static String blockUser = "$baseUrl/match/block";
  static String reportUser = "$baseUrl/match/report";

  static String interactWithMatch = "$baseUrl/match/interact";

//blindDate
  static String blindDate = "$baseUrl/blind-date";
  static String viewBlindDateMatchProfile = "/view-match-profile";
  static String selectBlindDateMatch = "/select-match";
  static String acceptBlindDate = "/accept";
  static String declineBlindDate = "/decline";
  static String rejectDateDetails = "/reject-details";
  static String confirmDateDetails = "/confirm-details";
  static String cancelDate = "/cancel";
  static String completeDate = "/complete";
  static String rateDate = "/feedBack";
  static String fetchMatchUserProfile = "/profile";

  //notifications
  static String notifications = "$baseUrl/notifications";
  static String notificationsCount = "/counts";
  static String markAllasRead = "/all";

  //rooms
  static String getRooms = "$baseUrl/chat-rooms?page=1&limit=10";
  static String createRoom = "$baseUrl/chat-rooms";
  static String joinRoom(String roomId){
    return '$baseUrl/chat-rooms/$roomId/join';
  }
    static String getRoomMembers(String roomId){
    return "$baseUrl/chat-rooms/$roomId/members?page=1&limit=16";
  }

  //payment
 static String getSubsriptionPlans = "$baseUrl/subscription/plans";
 static String getSubsriptionStatus = "$baseUrl/subscription/status";

 
}
