import 'package:dio/dio.dart';

abstract class OnboardingService {

  getInterest();

  getOnboardingQuestions();

  completeUserProfile(FormData payload);

}
