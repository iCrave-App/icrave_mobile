import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/chat/domain/service/agora_chat_service.dart';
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

  if (decodedAccessToken != null) {
    await prefs.setStringValue(CraveConstants.accessTokenExpiry, decodedAccessToken['payload']["exp_date"].toString());
  }

  if (decodeRefreshToken != null) {
    await prefs.setStringValue(CraveConstants.refreshTokenExpiry, decodeRefreshToken['payload']["exp_date"].toString());
  }

 String refreshExpire= await prefs.getStringValue(CraveConstants.refreshTokenExpiry);

  print(" await prefs.setStringValue(CraveConstants.refreshTokenExpiry, decodeRefreshToken!['payload']['exp_date;].toString());${refreshExpire}");
}

void clearAccessTokenPreferences(secureStorageService) async {

  if(Get.isRegistered<AgoraChatService>()){
    Get.find<AgoraChatService>().signOutChat();
  }

  await secureStorageService.setBooleanValue(CraveConstants.hasLoggedIn, false);
  await secureStorageService.removeValue(CraveConstants.accessToken);
  await secureStorageService.removeValue(CraveConstants.refreshToken);
  await secureStorageService.removeValue(CraveConstants.accessTokenExpiry);
  await secureStorageService.removeValue(CraveConstants.refreshTokenExpiry);
  await secureStorageService.removeValue(CraveConstants.userData);

}

String channel(String id) {
  final millis = DateTime.now().millisecondsSinceEpoch;
  final userId = Get.isRegistered<UserData>() ? Get.find<UserData>().id : "guest";
  return "${userId}_${id}_$millis";
}
