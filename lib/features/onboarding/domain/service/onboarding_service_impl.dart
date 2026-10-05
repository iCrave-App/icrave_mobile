import 'package:dio/dio.dart';
import 'package:icrave_mobile/features/auth/data/token_data.dart';
import 'package:icrave_mobile/features/onboarding/domain/repository/onboarding_repo.dart';
import 'package:icrave_mobile/features/onboarding/domain/service/onboarding_service.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';

import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';

class OnboardingServiceImpl implements OnboardingService {
  OnboardingRepo onboardingRepo;

  OnboardingServiceImpl(this.onboardingRepo);

  @override
  completeUserProfile(FormData payload) async {
    Response response = await onboardingRepo.completeUserProfile(payload);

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
    Response response = await onboardingRepo.getInterest();

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  getOnboardingQuestions() async {
    Response response = await onboardingRepo.getOnboardingQuestions();

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }

  @override
  getPersonalities() async {
    return ApiResponse(
      statusCode: 200,
      message: 'Personalities fetched successfully',
      data: [
        'Adventurous',
        'Introvert',
        'Extrovert',
        'Creative',
        'Ambitious',
        'Spontaneous',
        'Thoughtful',
        'Humorous',
        'Romantic',
        'Intellectual',
        'Empathetic',
        'Confident',
      ],
    );
  }

  @override
  getPhysicalAppearances(String gender) async {
    Response response = await onboardingRepo.getPhysicalAppearances(gender);

    int statusCode = response.statusCode ?? 000;

    Map<String, dynamic> responseBody = response.data;

    return ApiResponse(
        statusCode: statusCode,
        error: response.data["error"],
        message: response.data["message"],
        data: responseBody["data"]);
  }
}
