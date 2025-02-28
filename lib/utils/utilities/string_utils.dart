import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/services/jwt_decoder.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';

String truncateWithEllipsis(String text, int maxLength) {
  if (text.length <= maxLength) {
    return text;
  }
  return "${text.substring(0, maxLength)}....";
}


bool isSvg(String assetName) {
  return assetName.endsWith(".svg");
}


Map<String, dynamic>? decodeToken(String token) {
  String token = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiI2NzkxZWY4MzQ5NDQ2NzMzZDcxODEyOGEiLCJpYXQiOjE3MzkxMDc5MDUsImV4cCI6MTczOTExMTUwNX0.vj1245kft7AiJDszcM4Y2fygy-ejwxntWy-F1LN5T0M";
  try {
    Map<String, dynamic> decodedToken = decodeJwt(token);

    print('Header: ${decodedToken['header']}');
    print('Payload: ${decodedToken['payload']}');

    return decodedToken;
  } catch (e) {
    print('Error: $e');

  }
}

setUpTokens(SecureStorageService secureStorageService) async{

  CraveConstants.accessTokenData =
  await secureStorageService.getStringValue(CraveConstants.accessToken);

  print("CraveConstants.accessTokenData ${CraveConstants.accessTokenData}");

  CraveConstants.refreshTokenData =
  await secureStorageService.getStringValue(CraveConstants.refreshToken);

  print("CraveConstants.refreshTokenData ${CraveConstants.refreshTokenData}");

  CraveConstants.accessTokenExpiryData  =
  await secureStorageService.getStringValue(CraveConstants.accessTokenExpiry);

  print("CraveConstants.accessTokenExpiryData ${CraveConstants.accessTokenExpiryData}");

  CraveConstants.refreshTokenExpiryData= await secureStorageService
      .getStringValue(CraveConstants.refreshTokenExpiry);

  print("CraveConstants.refreshTokenExpiryData ${CraveConstants.refreshTokenExpiryData}");


}

setAuthenticationToken(SecureStorageService prefs ,String? authenticationToken, String? refreshToken) async{

  if(authenticationToken==null || refreshToken ==null) {
    throw Exception("Auth Token Exception");
  }

  await prefs.setStringValue(CraveConstants.accessToken, authenticationToken!);
  await prefs.setStringValue(CraveConstants.refreshToken, refreshToken!);

  Map<String, dynamic>? decodedAccessToken= decodeToken(authenticationToken);
  Map<String, dynamic>? decodeRefreshToken= decodeToken(refreshToken);

  await prefs.setStringValue(CraveConstants.accessTokenExpiry, decodedAccessToken!['payload']["exp_date"].toString());

 await prefs.setStringValue(CraveConstants.refreshTokenExpiry, decodeRefreshToken!['payload']["exp_date"].toString());

 String refreshExpire= await prefs.getStringValue(CraveConstants.refreshTokenExpiry);

  print(" await prefs.setStringValue(CraveConstants.refreshTokenExpiry, decodeRefreshToken!['payload']['exp_date;].toString());${refreshExpire}");
}

void clearAccessTokenPreferences(secureStorageService) async {
  await secureStorageService.setBooleanValue(CraveConstants.hasLoggedIn, false);
  await secureStorageService.removeValue(CraveConstants.accessToken);
  await secureStorageService.removeValue(CraveConstants.refreshToken);
  await secureStorageService.removeValue(CraveConstants.accessTokenExpiry);
  await secureStorageService.removeValue(CraveConstants.refreshTokenExpiry);
}