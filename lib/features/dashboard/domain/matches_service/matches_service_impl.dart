import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_repo/matches_repo.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

class MatchesServiceImpl implements MatchesService {
  MatchesRepo matchesRepo;

  MatchesServiceImpl(this.matchesRepo);

  @override
  getMatchPotentials(Map<String, dynamic> queryParameters) async{

    Response response = await matchesRepo.getMatchPotentials(queryParameters);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  interactWithMatch(Map<String, dynamic> payload) async{
    Response response = await matchesRepo.interactWithMatch(payload);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  loadNewMatches() async{
    Response response = await matchesRepo.loadNewMatches();

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  blockUser(Map<String, dynamic> payload) async {
    Response response = await matchesRepo.blockUser(payload);
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  reportUser(Map<String, dynamic> payload) async {
    Response response = await matchesRepo.reportUser(payload);
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  unmatchUser(Map<String, dynamic> payload) async {
    Response response = await matchesRepo.unmatchUser(payload);
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  getUserProfile(String idOrUsername) async {
    Response response = await matchesRepo.getUserProfile(idOrUsername);
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"],
        data: responseBody["data"]);
  }

  @override
  getInboundLikes({int page = 1, int limit = 20}) async {
    Response response = await matchesRepo.getInboundLikes(page: page, limit: limit);
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data is Map<String, dynamic> ? response.data : {};
    return ApiResponse(
        statusCode: statusCode,
        error: responseBody["error"] ?? false,
        message: responseBody["message"],
        data: responseBody["data"]);
  }
}