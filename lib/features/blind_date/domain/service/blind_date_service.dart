import 'package:dio/dio.dart';

abstract class BlindDateService {
  getInterest();
  getPhysicalAppearances(String gender);
  getPersonalities();

  createBlindDate(Map<String, dynamic> payload);

  getBlindDateDetails(String id);

  viewBlindDateMatchProfile(String id, String matchUserId);

  selectBlindDateMatch(String id, String matchUserId);
  acceptBlindDateMatch(String id);
  declineBlindDateMatch(String id);
  rejectBlindDateDetails(String id);
  confirmBlindDateMatch(String id);
  cancelBlindDate(String id);
  completeBlindDate(String id);
  rateDate(String id, Map<String, dynamic> payload);

  fetchMatchUserProfile(String id, String userId);

  loadBlindDateRequests();
  respondToBlindDateRequest(String blindDateId, bool accept);
  blockUser(String userId, String reason);

  reportUser(String userId, String reason);

}
