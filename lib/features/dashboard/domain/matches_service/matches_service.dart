abstract class MatchesService {

  getMatchPotentials(Map<String, dynamic> queryParameters);

  interactWithMatch(Map<String, dynamic> payload );

  loadNewMatches() {}

  blockUser(Map<String, dynamic> payload);

  reportUser(Map<String, dynamic> payload);

  unmatchUser(Map<String, dynamic> payload);

  getUserProfile(String idOrUsername);

  getInboundLikes({int page = 1, int limit = 20});
}
