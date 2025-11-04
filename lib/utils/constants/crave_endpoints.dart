class CraveEndpoints {
  static String baseUrl = "https://icrave-backend.onrender.com/api$version";
  static String version = "/v1";

  //auth
  static String register = "$baseUrl/auth/register";
  static String phoneLogin = "$baseUrl/auth/phone/login";
  static String verifyPhone = "$baseUrl/auth/phone/verify";
  static String googleAuth = "$baseUrl/auth/google";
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

  //common
  static String states = "$baseUrl/common/data/states";

  static String getMatchPotentials = "$baseUrl/match/potentials";
  static String getForYouMatchPotentials =
      "$baseUrl/match/potentials?matchType=for-you";
  static String getUsersWhoLikedMe = "$baseUrl/match/liked-me";
  static String getUsersYouLiked = "$baseUrl/match/i-liked";
  static String blockUser = "$baseUrl/match/block";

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
  static String blindDateRequests = "$baseUrl/blind-date/requests";
  static String respondToBlindDateRequest = "/respond";
  static String shareProfile = "$baseUrl/match/share-profile";
  static String reportUser = "$baseUrl/match/report";

  //notifications
  static String notifications = "$baseUrl/notifications";
  static String notificationsCount = "/counts";
  static String markAllasRead = "/all";

  //rooms
  static String getRooms = "$baseUrl/chat-rooms?page=1&limit=10";
  static String joinRoom(String roomId) {
    return '$baseUrl/chat-rooms/$roomId/join';
  }

  static String userSettings = "$baseUrl/settings";
  static String notificationSettings = "/notifications";
  static String privacySettings = "/privacy";
  static String searchSettings = "/search";
  static String appsettings = "/app";
  static String resetSettings = "/reset";

  static String subscriptions = "$baseUrl/payments/subscriptions";
  static String activeSubscriptions = "/active";
  static String cancelsubscription = "/cancel";

  static String verifyGooglePlayPurchase =
      "$baseUrl/payments/verify/google-play";
  static String verifyAppStorePurchase = "$baseUrl/payments/verify/app-store";
}
