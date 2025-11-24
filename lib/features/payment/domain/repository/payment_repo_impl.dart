import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/payment/domain/repository/payment_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';

class PaymentRepoImpl implements PaymentRepo {
  final Api api;
  
  PaymentRepoImpl(this.api);
  
  @override
  getSubsriptionPlans() async {
     
    try {
      return await api.dio.get(
        CraveEndpoints.getSubsriptionPlans,
          );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
  
  
  @override
  getSubsriptionStatus() async {
        try {
      return await api.dio.get(
        CraveEndpoints.getSubsriptionStatus,
          );
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }
}