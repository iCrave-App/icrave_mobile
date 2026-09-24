import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_repo/matches_repo.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/local_storage/storage_service.dart';

class MatchesRepoImpl implements MatchesRepo {
  final Api api;

  MatchesRepoImpl(this.api);

  @override
  getMatchPotentials(Map<String, dynamic> queryParameters) async {
    try {
      return await api.dio!.get(CraveEndpoints.getMatchPotentials,
          queryParameters: queryParameters);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  interactWithMatch(Map<String, dynamic> payload) async {
    try {
      return await api.dio!
          .post(CraveEndpoints.interactWithMatch, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  loadNewMatches() async {
    try {
      return await api.dio!.get(CraveEndpoints.getMatchPotentials,
          queryParameters: {"matchType": "match"});
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  blockUser(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.post(CraveEndpoints.blockUser, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  reportUser(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.post(CraveEndpoints.reportUser, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  unmatchUser(Map<String, dynamic> payload) async {
    try {
      return await api.dio!.post(CraveEndpoints.unmatchUser, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getUserProfile(String idOrUsername) async {
    try {
      return await api.dio!.get(CraveEndpoints.singleUser(idOrUsername));
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getInboundLikes({int page = 1, int limit = 20}) async {
    try {
      return await api.dio!.get(
        CraveEndpoints.getInboundLikes,
        queryParameters: {"page": page, "limit": limit},
      );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
}
