import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/payments/domain/repository/payment_repo.dart';

import '../../../../utils/constants/crave_endpoints.dart';
import '../../../../utils/services/backend/api.dart';

class PaymentRepoImpl implements PaymentRepo {
  final Api api;
  PaymentRepoImpl({
    required this.api,
  });

  @override
  cancelSubScriptions(String subScriptionId, String reason) async {
    try {
      return await api.dio.post(
          "${CraveEndpoints.subscriptions}/$subScriptionId${CraveEndpoints.cancelsubscription}",
          data: {"reason": reason});
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  loadActiveSubScriptions() async {
    try {
      return await api.dio.get(CraveEndpoints.activeSubscriptions);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  loadSubscriptions() async {
    try {
      return await api.dio.get(CraveEndpoints.subscriptions);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  verifyAppStorePurchase(Map<String, dynamic> payload, String plan) async {
    try {
      return await api.dio
          .post("${CraveEndpoints.verifyAppStorePurchase}", data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  verifyGooglePlayPurchase(Map<String, dynamic> payload, String plan) async{
    try {
      return await api.dio.post(
          "${CraveEndpoints.verifyGooglePlayPurchase}", data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }     
  }
}
