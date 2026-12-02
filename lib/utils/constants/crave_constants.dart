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

  // Production-configurable credentials via --dart-define (unified across Mobile, Web & Backend)
  static const String agoraAppId = String.fromEnvironment(
    'AGORA_APP_ID',
    defaultValue: '038086825234470891b2eff6849fab28',
  );
  static const String appKey = String.fromEnvironment(
    'AGORA_APP_KEY',
    defaultValue: '411272100#1466490',
  );

  static const String oneSignalId = String.fromEnvironment(
    'ONE_SIGNAL_ID',
    defaultValue: 'bdffcd16-80b2-43cb-ba4a-6483d6b96b63',
  );

  // Web Client ID from Google Cloud Console / Firebase Console → Authentication → Google → Web SDK config
  // Pass via --dart-define=GOOGLE_SERVER_CLIENT_ID=<your_web_client_id>.apps.googleusercontent.com
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  // Legal URLs — live website compliance endpoints
  static const String termsOfServiceUrl = 'https://icraveapp.com/terms';
  static const String privacyPolicyUrl = 'https://icraveapp.com/privacy';
  static const String cookiesPolicyUrl = 'https://icraveapp.com/cookies';
  static const String deleteAccountUrl = 'https://icraveapp.com/delete-account';
}
