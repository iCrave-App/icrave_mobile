// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:dio/dio.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';

import '../../../../utils/services/backend/api.dart';
import 'blind_date_repo.dart';

class BlindDateRepoImpl implements BlindDateRepo {
  final Api api;
  BlindDateRepoImpl({
    required this.api,
  });

  @override
  createBlindDate(Map<String, dynamic> payload) async {
    try {
      return await api.dio.post(CraveEndpoints.blindDate, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getBlindDateDetails(String id) async {
    try {
      return await api.dio.get("${CraveEndpoints.blindDate}/$id");
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  viewBlindDateMatchProfile(String id, String matchUserId) async {
    var payload = {"matchUserId": matchUserId};
    try {
      return await api.dio.patch(
          "${CraveEndpoints.blindDate}/$id${CraveEndpoints.viewBlindDateMatchProfile}",
          data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  selectBlindDateMatch(String id, String matchUserId) async {
    var payload = {"matchUserId": matchUserId};
    try {
      return await api.dio.post(
          "${CraveEndpoints.blindDate}/$id${CraveEndpoints.selectBlindDateMatch}",
          data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  acceptBlindDateMatch(String id) async {
    try {
      return await api.dio.patch(
          "${CraveEndpoints.blindDate}/$id${CraveEndpoints.acceptBlindDate}");
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  declineBlindDateMatch(String id) async {
    try {
      return await api.dio.patch(
          "${CraveEndpoints.blindDate}/$id${CraveEndpoints.declineBlindDate}");
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  rejectBlindDateDetails(String id) async {
    try {
      return await api.dio.patch(
          "${CraveEndpoints.blindDate}/$id${CraveEndpoints.rejectDateDetails}");
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  confirmBlindDateMatch(String id) async {
    try {
      return await api.dio.patch(
          "${CraveEndpoints.blindDate}/$id${CraveEndpoints.confirmDateDetails}");
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  cancelBlindDate(String id) async {
    try {
      return await api.dio
          .patch("${CraveEndpoints.blindDate}/$id${CraveEndpoints.cancelDate}");
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  completeBlindDate(String id) async {
    try {
      return await api.dio.patch(
          "${CraveEndpoints.blindDate}/$id${CraveEndpoints.completeDate}");
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  rateDate(String id, Map<String, dynamic> payload) async {
    try {
      return await api.dio.post(
          "${CraveEndpoints.blindDate}/$id${CraveEndpoints.rateDate}",
          data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getInterest() async {
    try {
      return await api.dio.get(CraveEndpoints.onboardingInterests);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getPhysicalAppearances(String gender) async {
    try {
      return await api.dio.get(CraveEndpoints.physicalAppearances,
          queryParameters: {'gender': gender});
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getPersonalities() {
    // TODO: implement getPersonalities
    throw UnimplementedError();
  }

  @override
  fetchMatchUserProfile(String id, String userId) async {
    try {
      return await api.dio.get(
          "${CraveEndpoints.blindDate}/$id${CraveEndpoints.fetchMatchUserProfile}/$userId");
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  blockUser(String userId, String reason) async {
    try {
      return await api.dio.post(CraveEndpoints.blockUser,
          data: {"targetUserId": userId, "reason": reason});
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  loadBlindDateRequests() {
   
    try {
      return api.dio.get(CraveEndpoints.blindDateRequests);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  reportUser(String userId, String reason) { 
    try {
      return api.dio.post(CraveEndpoints.reportUser,
          data: {"targetUserId": userId, "reason": reason});
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  respondToBlindDateRequest(String blindDateId, bool accept) {
  try {
      final endpoint = accept ? 'accept' : 'decline';
      return api.dio.patch(
          "${CraveEndpoints.blindDateRequests}/$blindDateId${CraveEndpoints.respondToBlindDateRequest}/$endpoint");
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

 
}
