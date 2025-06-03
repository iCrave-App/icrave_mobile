import 'package:dio/dio.dart';

abstract class OnboardingService {
  getInterest();

  getOnboardingQuestions();
  getPhysicalAppearances(String gender);
  getPersonalities();

  completeUserProfile(FormData payload);
}
