class CraveEndpoints {
  static const String _configuredBase = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://icrave-backend.onrender.com/api/v1',
  );
  static String version = "/v1";
  static String baseUrl = _configuredBase;

  //auth
  static String register = "$baseUrl/auth/register";
  static String phoneLogin = "$baseUrl/auth/phone/login";
  static String verifyPhone = "$baseUrl/auth/phone/verify";
  static String googleAuth = "$baseUrl/auth/google";
  static String appleAuth = "$baseUrl/auth/apple";
  static String verifyEmail = "$baseUrl/auth/verify-email";
  static String resendEmailVerification =
      "$baseUrl/auth/resend-verification-email";
  static String logout = "$baseUrl/auth/logout";
  static String refreshToken = "$baseUrl/auth/refresh";

  //Profile

  static String user = "$baseUrl/users";
  static String singleUser(String id) => "$user/single/$id";
  static String onboardingInterests = "$baseUrl/users/profile/interests";
  static String onboardingQuestions =
      "$baseUrl/users/profile/onboarding-questions?category=lifestyle";
  static String physicalAppearances =
      "$baseUrl/users/profile/physical-appearances";
  // static String personalities="$baseUrl/users/profile/personalities";
  static String completeProfileSetup = "$baseUrl/users/profile/setup";

  static String updateUserProfile = "$baseUrl/users/profile/update";
  static String updateLocation = "$baseUrl/users/profile/location";

  static String updatePushToken = "$baseUrl/users/pushToken";
  static String userProfile = "$baseUrl/users/profile";
  static String voiceBio = "$baseUrl/users/profile/voice-bio";
  static String verifyLiveliness = "$baseUrl/users/profile/verify-liveliness";
  static String userToken = "$baseUrl/users/token";
  static String userRtmToken = "$baseUrl/users/token/rtm";
  static String userRtcToken = "$baseUrl/users/token/rtc";
  static String notifyDirectMessage = "$baseUrl/chat/notify-message";
  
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
  static String unmatchUser = "$baseUrl/match/unmatch";

  static String interactWithMatch = "$baseUrl/match/interact";
  static String getInboundLikes = "$baseUrl/match/inbound-likes";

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
  static String getRooms({int page = 1, int limit = 20, String? categoryId, String? searchTerm}) {
    String url = "$baseUrl/chat-rooms?page=$page&limit=$limit";
    if (categoryId != null && categoryId.isNotEmpty) {
      url += "&categoryId=$categoryId";
    }
    if (searchTerm != null && searchTerm.isNotEmpty) {
      url += "&searchTerm=${Uri.encodeComponent(searchTerm)}";
    }
    return url;
  }
  static String getRoomCategories = "$baseUrl/chat-rooms/category";
  static String createRoom = "$baseUrl/chat-rooms";
  static String joinRoom(String roomId){
    return '$baseUrl/chat-rooms/$roomId/join';
  }
  static String getRoomMembers(String roomId){
    return "$baseUrl/chat-rooms/$roomId/members?page=1&limit=16";
  }

  // Live Stage Endpoints
  static String activeLiveStages = "$baseUrl/chat-rooms/active-stages";
  static String startLiveStage(String roomId) => "$baseUrl/chat-rooms/$roomId/stage/start";
  static String endLiveStage(String roomId) => "$baseUrl/chat-rooms/$roomId/stage/end";
  static String joinLiveStage(String roomId) => "$baseUrl/chat-rooms/$roomId/stage/join";
  static String leaveLiveStage(String roomId) => "$baseUrl/chat-rooms/$roomId/stage/leave";
  static String raiseHandLiveStage(String roomId) => "$baseUrl/chat-rooms/$roomId/stage/raise-hand";
  static String handleHandActionLiveStage(String roomId) => "$baseUrl/chat-rooms/$roomId/stage/hand-action";
  static String toggleStageMute(String roomId) => "$baseUrl/chat-rooms/$roomId/stage/mute";
  static String getLiveStageInfo(String roomId) => "$baseUrl/chat-rooms/$roomId/stage";

  // Flash Cravings Endpoints
  static String flashCravings = "$baseUrl/flash-cravings";
  static String myFlashCravings = "$baseUrl/flash-cravings/my";
  static String respondFlashCraving(String id) => "$baseUrl/flash-cravings/$id/respond";
  static String deleteFlashCraving(String id) => "$baseUrl/flash-cravings/$id";
  static String getFlashCravingsFeed({int page = 1, int limit = 30, String? category, double? latitude, double? longitude}) {
    String url = "$baseUrl/flash-cravings?page=$page&limit=$limit";
    if (category != null && category.isNotEmpty && category != 'all') {
      url += "&category=${Uri.encodeComponent(category)}";
    }
    if (latitude != null && longitude != null) {
      url += "&latitude=$latitude&longitude=$longitude";
    }
    return url;
  }

  // 3-Minute Blind Date Audio Roulette Endpoints
  static String speedDateRushStatus = "$baseUrl/blind-date/speed/rush-status";
  static String speedDateQueue = "$baseUrl/blind-date/speed/queue";
  static String speedDateLeave = "$baseUrl/blind-date/speed/leave";
  static String speedDateIcebreakers = "$baseUrl/blind-date/speed/icebreakers";
  static String speedDateReveal = "$baseUrl/blind-date/speed/reveal";
  static String speedDateSession(String channelId) => "$baseUrl/blind-date/speed/session/$channelId";

  //payment
  static String getSubsriptionPlans = "$baseUrl/subscription/plans";
  static String getSubsriptionStatus = "$baseUrl/subscription/status";

  // Virtual Gifting Endpoints
  static String giftCatalog = "$baseUrl/gifts/catalog";
  static String giftWallet = "$baseUrl/gifts/wallet";
  static String sendGift = "$baseUrl/gifts/send";
  static String topUpCoins = "$baseUrl/gifts/top-up";
  static String roomGifts(String roomId) => "$baseUrl/gifts/room/$roomId";
}
