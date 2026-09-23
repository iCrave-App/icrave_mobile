import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/dashboard/data/match_response.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/domain/matches_service/matches_service.dart';
import 'package:icrave_mobile/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/dashboard.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/home_screen.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/matched_screen.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
import 'package:icrave_mobile/utils/services/backend/api_response_model.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class ProfileController extends GetxController {

  final MatchesService _apiService = Get.find<MatchesService>();
  DashboardController dashboardCtrl = Get.put(DashboardController());
   

  blockUser(  PotentialMatch potentialMatch) async {
    showLoading();

    Map<String, dynamic> matchInfo = {
      "targetUserId": potentialMatch.matchUserId,
      "reason": " " //
    };

    try {
      ApiResponse response = await _apiService.blockUser(matchInfo);

      if (response.isSuccess) {
        NavigationService().pop();
        dashboardCtrl.loadMatches();
      } else {
        showError(response.message ?? "failed to get match ");
      }
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      NavigationService().pop();
    }
  }


  Future<void> handleManualAction(PotentialMatch profile,String action) async {
    try {
      if (dashboardCtrl.potentialMatches == null ||
          dashboardCtrl.potentialMatches!.isEmpty) {
        showError('No matches.');
        return;
      }


      final matchResponse = await dashboardCtrl.interactMatch(profile.profile.id, action);

      if (matchResponse?.isMatch == true && (action == 'like' || action == 'superlike')) {
        NavigationService().push(
          page: MatchedScreen.path,
          arguments: {"profile": profile},
        );
      }else{
        dashboardCtrl.loadMatches();
        NavigationService().pop();
      }

    } catch (e) {
      showError('Failed to process action: ${e.toString()}');
    }
  }

  unmatchUser(PotentialMatch potentialMatch) async {
    showLoading();

    Map<String, dynamic> matchInfo = {
      "targetUserId": potentialMatch.matchUserId,
    };

    try {
      ApiResponse response = await _apiService.unmatchUser(matchInfo);

      if (response.isSuccess) {
        NavigationService().pop();
        dashboardCtrl.loadMatches();
        showSuccess(response.message ?? "Unmatched successfully");
      } else {
        showError(response.message ?? "Failed to unmatch user");
      }
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      NavigationService().pop();
    }
  }

  reportUser(PotentialMatch potentialMatch, String reason) async {
    showLoading();

    Map<String, dynamic> matchInfo = {
      "targetUserId": potentialMatch.matchUserId,
      "reason": reason
    };

    try {
      ApiResponse response = await _apiService.reportUser(matchInfo);

      if (response.isSuccess) {
        NavigationService().pop();
        dashboardCtrl.loadMatches();
        showSuccess("User reported successfully");
      } else {
        showError(response.message ?? "Failed to report user");
      }
    } catch (e) {
      showError("An error occurred: $e");
    } finally {
      NavigationService().pop();
    }
  }
}


