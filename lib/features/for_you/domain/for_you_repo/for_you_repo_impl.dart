import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_repo/for_you_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';

class ForYouRepoImpl implements ForYouRepo{

 final Api api;
  ForYouRepoImpl(this.api);

  @override
  getForYouMatchPotentials(Map<String, dynamic> queryParameters) async {
      try {
      return await api.dio!.get(CraveEndpoints.getForYouMatchPotentials,
          queryParameters: queryParameters);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getUsersWhoLikedMe(Map<String, dynamic> queryParameters) async {
    try {
      return await api.dio!.get(CraveEndpoints.getUsersWhoLikedMe,
          queryParameters: queryParameters);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getUsersYouLiked(Map<String, dynamic> queryParameters) async {
    try {
      return await api.dio!.get(CraveEndpoints.getUsersYouLiked,
          queryParameters: queryParameters);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  // @override
  // loadNewForYouMatches() async {
  //   try {
  //     return await api.dio!.get(CraveEndpoints.getForYouMatchPotentials,
  //         queryParameters: {"matchType": "for-you"});
  //   } on DioError catch (e) {
  //     return api.handleError(e);
  //   }
  // }
}