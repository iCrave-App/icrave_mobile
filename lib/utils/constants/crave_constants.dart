import 'package:icrave_mobile/features/auth/data/user_data.dart';

class CraveConstants{
  static const String kThemeMode = 'theme_mode';
  static const String kColorPalette = 'color_palette';

  static const baseImg="assets/images";
  static const baseSvg="assets/svgs";
  static const baseJson="assets/json";
  static const baseGifs="assets/gifs";
  static const baseFonts="assets/fonts";
  static const baseVideos="assets/videos";

  static const hasLoggedIn="HAS_LOGGED_IN";
  static const accessToken="ACCESS_TOKEN";
  static const refreshToken="REFRESH_TOKEN";
  static const userData="USER_DATA";
  static const accessTokenExpiry="ACCESS_TOKEN_EXPIRY";
  static const refreshTokenExpiry="REFRESH_TOKEN_EXPIRY";

  static String accessTokenData="";
  static String refreshTokenData="";
  static String accessTokenExpiryData="";
  static String refreshTokenExpiryData="";


  //int
  static const int splashAnimationDuration = 1500; // Animation duration [milliseconds]
  static const int responseTimeOut = 60000; // api response timeout
  static const int connectionTimeOut = 60000; // api connection timeout
  static const int otpMaxLength = 6;

  static String matchDistance= "MATCH_DISTANCE";
  static String minAge="MIN_AGE";
  static String maxAge="MAX_AGE";

  static UserData? user;

  static const String agoraAppId="3b7ea90f3a82434da4eaddcd9f9bed46";
  static const String appKey = "71421982#1498198";


}