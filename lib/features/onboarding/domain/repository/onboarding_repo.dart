import 'package:dio/dio.dart';

abstract class OnboardingRepo {

  getInterest();

  getOnboardingQuestions();
 getPhysicalAppearances(String gender);
  getPersonalities();
  completeUserProfile(FormData payload);

}
