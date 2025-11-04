import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/blind_date/domain/service/blind_date_service.dart';

import '../../../../utils/services/backend/api_response_model.dart';
import '../repository/blind_date_repo.dart';

class BlindDateServiceImpl implements BlindDateService {
  BlindDateRepo blindDateRepo;

  BlindDateServiceImpl(this.blindDateRepo);

  @override
  acceptBlindDateMatch(String id) async{
    Response response = await blindDateRepo.acceptBlindDateMatch(id);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  cancelBlindDate(String id) async{
  Response response = await blindDateRepo.cancelBlindDate(id);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],                                                                       
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  completeBlindDate(String id) async{
  Response response = await blindDateRepo.completeBlindDate(id);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  confirmBlindDateMatch(String id) async{
  Response response = await blindDateRepo.confirmBlindDateMatch(id);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  Future<ApiResponse> createBlindDate(Map<String, dynamic> payload) async {
    Response response = await blindDateRepo.createBlindDate(payload);

    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;

    ApiResponse apiResponse = ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
    return apiResponse;
  }

  @override
  getBlindDateDetails(String id) async {
    Response response = await blindDateRepo.getBlindDateDetails(id);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  viewBlindDateMatchProfile(String id,String matchUserId) async {

    Response response = await blindDateRepo.viewBlindDateMatchProfile(id,matchUserId);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  selectBlindDateMatch(String id, String matchUserId) async {
    Response response =
        await blindDateRepo.selectBlindDateMatch(id, matchUserId);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  getInterest() async {
    Response response = await blindDateRepo.getInterest();

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  getPersonalities() {
    // TODO: implement getPersonalities
    throw UnimplementedError();
  }

  @override
  getPhysicalAppearances(String gender) async {
    Response response = await blindDateRepo.getPhysicalAppearances(gender);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  rateDate(String id,Map<String, dynamic> payload) async {
    Response response = await blindDateRepo.rateDate(id,payload);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  rejectBlindDateDetails(String id) async{
    Response response = await blindDateRepo.rejectBlindDateDetails(id);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  declineBlindDateMatch(String id) async{
  Response response = await blindDateRepo.declineBlindDateMatch(id);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }


  @override
  fetchMatchUserProfile(String id, String userId)async{
    Response response = await blindDateRepo.fetchMatchUserProfile(id, userId);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
  
  @override
  blockUser(String userId, String reason) async{ 
    Response response = await blindDateRepo.blockUser(userId, reason);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
  
  @override
  loadBlindDateRequests() async {
    Response response = await blindDateRepo.loadBlindDateRequests();
    int statusCode = response.statusCode ?? 000;  
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
  
  @override
  reportUser(String userId, String reason)async {
  Response response = await blindDateRepo.reportUser(userId, reason);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
  
  @override
  respondToBlindDateRequest(String blindDateId, bool accept) async {
 Response response = await blindDateRepo.respondToBlindDateRequest(blindDateId, accept);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
  


  
}
