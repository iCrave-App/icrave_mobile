import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/auth/domain/repository/auth_repo.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/services/local_storage/storage_service.dart';

class OnboardingRepoImpl implements OnboardingRepo {
  final Api api;

  OnboardingRepoImpl(this.api);

  @override
  completeUserProfile(FormData payload) async {
    try {
      return await api.dio!
          .post(CraveEndpoints.completeProfileSetup, data: payload);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getInterest() async {
    try {
      return await api.dio!.get(CraveEndpoints.onboardingInterests);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getOnboardingQuestions() async {
    try {
      return await api.dio!.get(CraveEndpoints.onboardingQuestions);
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getPhysicalAppearances(String gender) async {
    try {
      return await api.dio!.get(CraveEndpoints.physicalAppearances,
          queryParameters: {'gender': gender});
    } on DioError catch (e) {
      return api.handleError(e);
    }
  }

  @override
  getPersonalities() async {
    // try {
    //   return await api.dio!.get(CraveEndpoints.personalities);
    // } on DioError catch (e) {
    //   return api.handleError(e);
    // }
  }
}
