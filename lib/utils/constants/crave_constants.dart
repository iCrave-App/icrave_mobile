import 'package:icrave_mobile/features/auth/data/user_data.dart';

class CraveConstants {
  static const String kThemeMode = 'theme_mode';
  static const String kColorPalette = 'color_palette';

  static const baseImg = "assets/images";
  static const baseSvg = "assets/svgs";
  static const baseJson = "assets/json";
  static const baseGifs = "assets/gifs";
  static const baseFonts = "assets/fonts";
  static const baseVideos = "assets/videos";

  static const hasLoggedIn = "HAS_LOGGED_IN";
  static const accessToken = "ACCESS_TOKEN";
  static const refreshToken = "REFRESH_TOKEN";
  static const userData = "USER_DATA";
  static const accessTokenExpiry = "ACCESS_TOKEN_EXPIRY";
  static const refreshTokenExpiry = "REFRESH_TOKEN_EXPIRY";
  static const gender = "USER_GENDER";

  static String accessTokenData = "";
  static String refreshTokenData = "";
  static String accessTokenExpiryData = "";
  static String refreshTokenExpiryData = "";

  //int
  static const int splashAnimationDuration =
      1500; // Animation duration [milliseconds]
  static const int responseTimeOut = 60000; // api response timeout
  static const int connectionTimeOut = 60000; // api connection timeout
  static const int otpMaxLength = 6;

  static String matchDistance = "MATCH_DISTANCE";
  static String minAge = "MIN_AGE";
  static String maxAge = "MAX_AGE";

  static const String agoraAppId = "038086825234470891b2eff6849fab28";
  static const String appKey = "411272100#1466490";

  static const String oneSignalId = "bdffcd16-80b2-43cb-ba4a-6483d6b96b63";

  // Web Client ID from Firebase Console → Authentication → Sign-in method → Google → Web SDK configuration
  static const String googleServerClientId = "";

  // Legal URLs — update these with your live website URLs before resubmitting
  static const String termsOfServiceUrl = 'https://icraveapp.com/terms';
  static const String privacyPolicyUrl = 'https://icraveapp.com/privacy';
  static const String cookiesPolicyUrl = 'https://icraveapp.com/cookies';
  
  /*
  AGORA_ORG_NAME = "411272100"
  AGORA_BASE_URL = "https://a41.chat.agora.io"
  AGORA_APP_NAME = "1466490"
  AGORA_APP_ID = "038086825234470891b2eff6849fab28"
  AGORA_APP_KEY = "411272100#1466490"
  AGORA_APP_CERTIFICATE = "5ad6338f43ac4a3599bd613f009b0cc0"

   */
}
