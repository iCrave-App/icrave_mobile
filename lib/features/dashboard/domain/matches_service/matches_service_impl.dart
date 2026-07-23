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
}