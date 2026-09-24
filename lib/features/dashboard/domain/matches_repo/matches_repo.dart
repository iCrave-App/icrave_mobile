import 'package:dio/dio.dart';

abstract class MatchesRepo {

  getMatchPotentials(Map<String, dynamic> queryParameters);

  interactWithMatch(Map<String, dynamic> payload );

  blockUser(Map<String, dynamic> payload);

  reportUser(Map<String, dynamic> payload);

  unmatchUser(Map<String, dynamic> payload);

  getUserProfile(String idOrUsername);

  getInboundLikes({int page = 1, int limit = 20});

  loadNewMatches() {}



}
