import 'package:dio/dio.dart';

abstract class OnboardingRepo {

  getInterest();

  getOnboardingQuestions();

  completeUserProfile(FormData payload);

}
