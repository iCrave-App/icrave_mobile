import 'dart:developer';

import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/data/date_details.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/matches_screen.dart';
import 'package:dio/dio.dart' as DIO;
import 'package:icrave_mobile/features/blind_date/presentation/screens/terms_and_conditions.dart';
import 'package:icrave_mobile/features/chat/presentation/screens/conversation_screen.dart';
import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/constants/crave_enums.dart';
import '../../../../utils/services/backend/api_response_model.dart';
import '../../../../utils/services/local_storage/secure_storage_service.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../../utils/services/subscription_access_service.dart';
import '../../../../utils/widgets/dialogs.dart';
import '../../../auth/data/user_data.dart';
import '../../../dashboard/data/potential_match.dart' as potential_match;
import '../../../dashboard/domain/matches_service/matches_service.dart';
import '../../../dashboard/presentation/screens/dashboard.dart';
import '../../../onboarding/data/interest.dart';
import '../../../onboarding/data/interest_list.dart';
import '../../../onboarding/data/physical_appearance.dart';
import '../../data/blind_date_response.dart';
import '../../domain/service/blind_date_service.dart';
import '../screens/blind_date_form.dart';
import '../screens/blind_date_screen.dart';
import '../screens/blind_date_sent.dart';
import '../screens/match_profile_screen.dart';
import '../screens/meet_match.dart';
import '../screens/send_match_message.dart';

class BlindDateController extends GetxController {
  final BlindDateService _apiService = Get.find<BlindDateService>();
  SecureStorageService _secureStorageService = SecureStorageService();
  bool hasCompletedBlindDatesetup = false;
  // UserData userData = Get.find<UserData>();

  InterestList interestList = InterestList(interests: []);
  PhysicalAppearanceList physicalAppearanceList =
      PhysicalAppearanceList(physicalAppearances: []);

  RxList<PhysicalAppearance> physicalAppearancesList =
      <PhysicalAppearance>[].obs;

  RxList<Interest> selectedList = <Interest>[].obs;

  Rx<DateType?> selectedDateType = Rx<DateType?>(null);
  Rx<AgePreferenceType?> selectedAgePreference = Rx<AgePreferenceType?>(null);

  RxString? blindDateId;
  Rx<BlindDateDetails?> blindDateDetails = Rx<BlindDateDetails?>(null);
  Rx<MatchUserProfile?> matchUserProfile = Rx<MatchUserProfile?>(null);

  void onDateTypeSelected(DateType type) {
    selectedDateType.value = type;
    update();
  }

  void reset() {
    hasCompletedBlindDatesetup = false;

    selectedDateType.value = null;
    selectedAgePreference.value = null;

    physicalAppearancesList.clear();
    selectedList.clear();

    // blindDateId = null;
    // blindDateDetails.value = null;

    // interestList = InterestList(interests: []);
    // physicalAppearanceList = PhysicalAppearanceList(physicalAppearances: []);

    update();
  }

  void onAgePreferenceSelected(AgePreferenceType type) {
    selectedAgePreference.value = type;
    update();
  }

  movetoMatches() async {
    await fetchBlindDateDetails(false);
    // NavigationService().push(page: BlindDateSent.path);
    // hasCompletedBlindDatesetup = true;
  }

  blindDateNav() {
    final hasPaidAccess = Get.isRegistered<SubscriptionAccessService>()
        ? Get.find<SubscriptionAccessService>().canUseBlindDate
        : false;
    if (!hasPaidAccess) {
      showError("Blind Date is available on Gold only.");
      return;
    }
    if (hasCompletedBlindDatesetup == true) {
      NavigationService().push(page: MatchesScreen.path);
    } else {
      NavigationService().push(page: BlindDateScreen.path);
    }
  }

  onAppearanceSelected(PhysicalAppearance appearance) {
    if (physicalAppearancesList.any((item) => item.id == appearance.id)) {
      physicalAppearancesList.removeWhere((item) => item.id == appearance.id);
      print('Removed: ${appearance.name}');
    } else {
      if (physicalAppearancesList.length <= 4) {
        // Limit to 5 selections
        physicalAppearancesList.add(appearance);
        print('Added: ${appearance.name}');
      }
    }
    update();
  }

  bool checkSelectedAppearance(PhysicalAppearance appearance) {
    return physicalAppearancesList.contains(appearance);
  }

  onSelect(Interest interest) {
    //
    if (selectedList.any((item) => item.id == interest.id)) {
      selectedList.removeWhere((item) => item.id == interest.id);
      print('Removed: ${interest.name}');
    } else {
      if (selectedList.length <= 4) {
        selectedList.add(interest);
        print('Added: ${interest.name}');
      }
    }
    update();
  }

  bool checkSelected(Interest interest) {
    return selectedList.contains(interest);
  }

  Future<void> getInterests() async {
    showLoading();
    try {
      ApiResponse response = await _apiService.getInterest();
      NavigationService().pop();
      if (response.isSuccess) {
        interestList = InterestList.fromJson(response.data);
        // NavigationService().push(page: PreferencesScreen.path);
        NavigationService().push(page: BlindDateForm.path);
      } else {
        showError(response.message ?? "Failed to get Interests");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }

  Future<void> getPhysicalAppearances(UserData userData) async {
    showLoading();
    try {
      String gender = userData.gender;
      if (gender == "male" || gender == "MALE") {
        gender = "female";
      } else {
        gender = "male";
      }
      // await _secureStorageService.getStringValue(CraveConstants.gender);
      ApiResponse response = await _apiService.getPhysicalAppearances(gender);
      NavigationService().pop();
      if (response.isSuccess) {
        physicalAppearanceList = PhysicalAppearanceList.fromJson(response.data);
      } else {
        showError(response.message ?? "Failed to get Physical Appearances");
      }
    } catch (e) {
      NavigationService().pop();
      showError("An error occurred: $e");
    }
  }

  gotoBlindDateForm(UserData userData) async {
    await getPhysicalAppearances(userData);
    await getInterests();
  }

  goToTerms() {
    NavigationService().push(page: TermsAndConditions.path);
  }

  agreeToTermsAndCreateBlindDate() async {
    showLoading();
    try {
      final requestPayload = {
        "dateType": selectedDateType.value?.label,
        "preferences": {
          "agePreferenceType": selectedAgePreference.value?.label,
          "physicalAppearances":
              physicalAppearancesList.map((e) => e.id).toList(),
          "interests": selectedList.map((e) => e.id).toList(),
        }
      };

      ApiResponse response = await _apiService.createBlindDate(requestPayload);
      NavigationService().pop();
      if (response.isSuccess) {
        log("create blinddate res ${response.data}");
        BlindDateRes res = BlindDateRes.fromJson(response.data);
        log("create blinddate resRes ${res}");
        blindDateId = res.id.obs;
        log(" blinddate id inside create blinddate res ${blindDateId?.value}");
        if (blindDateId!.value.isEmpty) {
          showError(response.message ?? "null blinddate Id");
        } else {
          gotoBlindDateSent();
        }

        // return res;
      } else {
        showError(response.message ?? "Failed to create blindDate");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  gotoBlindDateSent() {
    NavigationService().push(page: BlindDateSent.path);
  }

  fetchBlindDateDetails(bool? isfromDecline) async {
    showLoading();
    try {
      print("blindDate id ${blindDateId?.value}");
      ApiResponse response =
          await _apiService.getBlindDateDetails(blindDateId?.value ?? "");
      NavigationService().pop();
      if (response.isSuccess) {
        var res = BlindDateDetails.fromJson(response.data);
        blindDateDetails.value = res;
        log("blindDate details ${res}");
        if (isfromDecline ?? false) {
          NavigationService().pushUntil(page: MatchesScreen.path);
        } else {
          NavigationService().push(page: MatchesScreen.path);
        }
      } else {
        showError(response.message ?? "Failed to get Physical Appearances");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  viewBlindDateMatch(matchUserId) async {
    showLoading();
    try {
      ApiResponse response = await _apiService.viewBlindDateMatchProfile(
          blindDateId?.value ?? "", matchUserId);
      NavigationService().pop();
      if (response.isSuccess) {
        return true;
      } else {
        showError(response.message ?? "Failed to get Physical Appearances");
        return false;
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  selectDateMatch(matchUserId, Matche match) async {
    showLoading();
    try {
      ApiResponse response = await _apiService.selectBlindDateMatch(
          blindDateId?.value ?? "", matchUserId);
      NavigationService().pop();
      if (response.isSuccess) {
        NavigationService().push(
          page: MeetMatch.path,
          arguments: match,
        );
      } else {
        showError(response.message ?? "Failed to get Physical Appearances");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  goToSendMessageScreen(Matche match) async {
    final profile = match.profile;
    String targetAgoraUsername = profile.agoraUsername;
    if (targetAgoraUsername.isEmpty) {
      showLoading();
      try {
        if (Get.isRegistered<MatchesService>()) {
          final matchesService = Get.find<MatchesService>();
          final profileRes = await matchesService.getUserProfile(profile.id);
          if (profileRes.isSuccess && profileRes.data != null) {
            targetAgoraUsername = profileRes.data['agoraUsername']?.toString() ?? '';
          }
        }
      } catch (e) {
        log('Error fetching blind date match profile: $e', name: 'BlindDateController');
      } finally {
        hideLoading();
      }
    }

    if (targetAgoraUsername.isEmpty) {
      showError('Chat unavailable. Match does not have a chat username yet.');
      return;
    }

    final matchPictures = profile.pictures
        .map<potential_match.Picture>((pic) => potential_match.Picture(
              url: pic.url,
              current: pic.current,
              order: pic.order,
            ))
        .toList();

    final potentialMatch = potential_match.PotentialMatch(
      id: match.id,
      matchUserId: profile.id,
      interestOverlap: profile.compatibilityScore,
      matchScore: profile.compatibilityScore.toDouble(),
      questionCompatibility: profile.compatibilityScore,
      distance: profile.distance,
      profile: potential_match.Profile(
        id: profile.id,
        firstName: profile.firstName,
        address: '',
        pictures: matchPictures,
        agoraUsername: targetAgoraUsername,
        age: profile.age,
      ),
    );

    NavigationService().push(
      page: ConversationScreen.path,
      arguments: {
        'userData': potentialMatch,
      },
    );
  }

  acceptDateMatch({dynamic id}) async {
    showLoading();
    try {
      ApiResponse response =
          await _apiService.acceptBlindDateMatch(blindDateId?.value ?? id);
      NavigationService().pop();
      if (response.isSuccess) {
        showSuccess(response.message ?? "Date match accepted successfully");
        // fetchBlindDateDetails(true);
        return true;
      } else {
        showError(response.message ?? "Failed to get Physical Appearances");
        return false;
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
      return false;
    }
  }

  goBackafterDecline() {
    fetchBlindDateDetails(true);
  }

  declineDateMatch({dynamic id}) async {
    showLoading();
    try {
      ApiResponse response = await _apiService.declineBlindDateMatch(
        blindDateId?.value ?? id,
      );
      NavigationService().pop();
      if (response.isSuccess) {
        showSuccess(response.message ?? "Date match declined successfully");
        // fetchBlindDateDetails(true);
      } else {
        showError(response.message ?? "Failed to get Physical Appearances");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  fetchMatchUserProfile(id, userId) async {
    showLoading();
    try {
      ApiResponse response =
          await _apiService.fetchMatchUserProfile(id, userId);
      NavigationService().pop();
      if (response.isSuccess) {
        var res = MatchUserProfile.fromJson(response.data);
        matchUserProfile.value = res;
        log("match user profile ${res}");
        NavigationService().push(page: MatchProfileScreen.path);
      } else {
        showError(response.message ?? "Failed to get Match User Profile");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  rejectDateDetails(id) async {
    showLoading();
    try {
      ApiResponse response = await _apiService.rejectBlindDateDetails(id);
      NavigationService().pop();
      if (response.isSuccess) {
        var res = response.data;
        showSuccess(res['message']);
      } else {
        showError(response.message ?? "Failed to reject date details");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  confirmDateDetails(id) async {
    showLoading();
    try {
      ApiResponse response = await _apiService.confirmBlindDateMatch(id);
      NavigationService().pop();
      if (response.isSuccess) {
        var res = response.data;
        showSuccess(res['message']);
      } else {
        showError(response.message ?? "Failed to confirm date details");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  cancelDate(id) async {
    showLoading();
    try {
      ApiResponse response = await _apiService.cancelBlindDate(id);
      NavigationService().pop();
      if (response.isSuccess) {
        var res = response.data;
        showSuccess(res['message']);
      } else {
        showError(response.message ?? "Failed to cancel date");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  completeDate(id) async {
    showLoading();
    try {
      ApiResponse response = await _apiService.completeBlindDate(id);
      NavigationService().pop();
      if (response.isSuccess) {
        var res = response.data;
        showSuccess(res['message']);
      } else {
        showError(response.message ?? "Failed to complete date");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }

  rateDate(id, double rating, String feedback) async {
    showLoading();
    try {
      var payload = {
        "rating": rating,
        "feedback": feedback,
      };
      ApiResponse response = await _apiService.rateDate(id, payload);
      NavigationService().pop();
      if (response.isSuccess) {
        var res = response.data;
        showSuccess(res['message']);
      } else {
        showError(response.message ?? "Failed to rate date");
      }
    } catch (e, stack) {
      NavigationService().pop();
      print(stack);
      showError("An error occured: $e");
    }
  }
}
