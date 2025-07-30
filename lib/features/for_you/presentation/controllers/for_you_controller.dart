import 'package:get/get.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/domain/for_you_service/for_you_service.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class ForYouController extends GetxController {

final ForYouService _apiService = Get.find<ForYouService>();
 RxList<ForYouPotentialMatch> forYouPotentialMatches = <ForYouPotentialMatch>[].obs;
RxBool isValidresponse = true.obs;
 RxBool isLoadingMatches = true.obs;

 @override
 void onInit(){
  super.onInit();
   print("loaddinggg matcesss for you");
  loadMatches();
 }

  Future<Map<String, dynamic>> loadMatchesParameters(limit) async {
    return {
      //  "maxDistance": distance.value == 0 ? 200 : distance.value,
      //  "minAge":minAge.value == 0 ? 18: minAge.value,
      //  "maxAge": maxAge.value == 0 ? 100 : maxAge.value,
      "page": 1,
      "limit": limit
    };
  }

  loadMatches({limit = 10}) async {
    try {
      ApiResponse response = await _apiService
          .getForYouMatchPotentials(await loadMatchesParameters(limit));

      if (response.isSuccess) {
        if (response.data['data'] != null) {
          forYouPotentialMatches!.value = response.data['data']
              .map<ForYouPotentialMatch>((q) => ForYouPotentialMatch.fromJson(q))
              .toList();
          isValidresponse.value = true;
        } else {
          isValidresponse.value = false;
        }
      } else {
        isValidresponse.value = false;
        showError(response.message ?? "failed to get matches");
      }
    } catch (e) {
      isValidresponse.value = false;
      showError("An error occurred: $e");
    } finally {
      isLoadingMatches.value = false;
    }
  }


}