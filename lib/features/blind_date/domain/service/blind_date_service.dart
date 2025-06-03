import 'package:dio/dio.dart';

abstract class BlindDateService {
  getInterest();
  getPhysicalAppearances(String gender);
  getPersonalities();

  createBlindDate(FormData payload);

  getBlindDateDetails(String id);
  viewBlindDateMatchProfile(String id);
  selectBlindDateMatch(
    String id,
  );
  acceptBlindDateMatch(String id);
  rejectBlindDateMatch(String id);
  rejectBlindDateDetails(String id);
  confirmBlindDateMatch(String id);
  cancelBlindDate(String id);
  completeBlindDate(String id);
  rateDate(String id);
}
