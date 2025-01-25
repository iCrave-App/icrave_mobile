import 'package:icrave_mobile/features/onboarding/data/interest.dart';

class InterestList {
  List<Interest> interests;

  InterestList({required this.interests});

  factory InterestList.fromJson(List<dynamic> jsonList) {
    return InterestList(
      interests: jsonList.map((json) => Interest.fromJson(json)).toList(),
    );
  }


  List<Map<String, dynamic>> toJson() {
    return interests.map((interest) => interest.toJson()).toList();
  }
}
