import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/payment/domain/repository/payment_repo.dart';
import 'package:icrave_mobile/features/payment/domain/service/payment_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

class PaymentServiceImpl implements PaymentService {

  PaymentRepo paymentRepo;
  PaymentServiceImpl(this.paymentRepo);
  @override
  getSubsriptionPlans() async {
     Response response = await paymentRepo.getSubsriptionPlans();

    int statusCode = response.statusCode ?? 000;
    final body = response.data;
    final error = body is Map<String, dynamic> ? (body["error"] ?? false) : false;
    final message = body is Map<String, dynamic> ? body["message"] : null;

    return ApiResponse(
      statusCode: statusCode,
      error: error,
      message: message,
      data: body,
    );
  }
  
  @override
  getSubsriptionStatus() async{
      Response response = await paymentRepo.getSubsriptionStatus();

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
}
