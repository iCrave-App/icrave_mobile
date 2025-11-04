import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/payments/domain/repository/payment_repo.dart';
import 'package:icrave_mobile/features/payments/domain/service/payment_service.dart';

import '../../../../utils/services/backend/api_response_model.dart';

class PaymentServiceImpl implements PaymentService {
  PaymentRepo paymentRepo;

  PaymentServiceImpl(this.paymentRepo);

  @override
  cancelSubScriptions(String subScriptionId, String reason) async {
    Response response =
        await paymentRepo.cancelSubScriptions(subScriptionId, reason);
    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  loadActiveSubScriptions() async {
    Response response = await paymentRepo.loadActiveSubScriptions();
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  loadSubscriptions() async {
    Response response = await paymentRepo.loadSubscriptions();
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  verifyAppStorePurchase(Map<String, dynamic> payload, String plan) async {
    Response response = await paymentRepo.verifyAppStorePurchase(payload, plan);
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  verifyGooglePlayPurchase(Map<String, dynamic> payload, String plan) async {
    Response response =
        await paymentRepo.verifyGooglePlayPurchase(payload, plan);
    int statusCode = response.statusCode ?? 000;
    Map<String, dynamic> responseBody = response.data;
    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
}
