import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_repo/for_you_repo.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_service/for_you_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

class ForYouServiceImpl implements ForYouService{
ForYouRepo forYouRepo;
 ForYouServiceImpl(this.forYouRepo);


  @override
  getForYouMatchPotentials(Map<String, dynamic> queryParameters) async {
   Response response = await forYouRepo.getForYouMatchPotentials(queryParameters);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  getUsersWhoLikedMe(Map<String, dynamic> queryParameters) async {
    Response response = await forYouRepo.getUsersWhoLikedMe(queryParameters);

    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  getUsersYouLiked(Map<String, dynamic> queryParameters) async {
    Response response = await forYouRepo.getUsersYouLiked(queryParameters);

    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
}